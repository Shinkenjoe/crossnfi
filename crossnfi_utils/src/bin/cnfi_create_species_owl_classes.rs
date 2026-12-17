use crossnfi_utils::{connect_crossnfi};
use anyhow::{Context, Result};
use std::collections::BTreeSet;
use std::fmt::Write as FmtWrite;
use tokio_postgres::{Row};
use xshell::{cmd, Shell};
use std::path::{PathBuf};

#[derive(Debug)]
struct SpeciesRecord {
    id: String,
    scientificname: Option<String>,
    authorship: Option<String>,
    taxgroup: Option<String>,
    bwi_scientific: Option<String>,
    bwi_name_de: Option<String>,
    bwi_name_en: Option<String>,
    bwi_all_codes: Option<Vec<i32>>,
    fia_scientific: Option<String>,
    fia_common_name: Option<String>,
    fia_all_codes: Option<Vec<i32>>,
    ifn_scientific: Option<String>,
    ifn_common_name: Option<String>,
    
}

impl TryFrom<Row> for SpeciesRecord {
    type Error = tokio_postgres::Error;

    fn try_from(row: Row) -> std::result::Result<Self, Self::Error> {
        Ok(Self {
            id: row.try_get("id")?,
            scientificname: row.try_get("scientificname")?,
            authorship: row.try_get("authorship")?,
            taxgroup: row.try_get("taxgroup")?,
            bwi_scientific: row.try_get("bwi_scientific")?,
            bwi_name_de: row.try_get("bwi_name_de")?,
            bwi_name_en: row.try_get("bwi_name_en")?,
            bwi_all_codes: row.try_get("bwi_all_codes")?,
            fia_scientific: row.try_get("fia_scientific")?,
            fia_common_name: row.try_get("fia_common_name")?,
            fia_all_codes: row.try_get("fia_all_codes")?,
            ifn_scientific: row.try_get("ifn_scientific")?,
            ifn_common_name: row.try_get("ifn_common_name")?,
            
        })
    }
}

/// Escapes special characters for valid Turtle string literals.
fn escape_ttl_string(input: &str) -> String {
    let mut escaped = String::with_capacity(input.len());
    for ch in input.chars() {
        match ch {
            '\\' => escaped.push_str("\\\\"),
            '"' => escaped.push_str("\\\""),
            '\n' => escaped.push_str("\\n"),
            '\r' => escaped.push_str("\\r"),
            '\t' => escaped.push_str("\\t"),
            _ => escaped.push(ch),
        }
    }
    escaped
}

/// Helper to return a trimmed, non-empty string if present.
fn clean_opt(opt: &Option<String>) -> Option<&str> {
    opt.as_deref().map(str::trim).filter(|s| !s.is_empty())
}

/// Maps `taxgroup` values to local ontology classes.
fn map_superclass(taxgroup: Option<&str>) -> Option<&'static str> {
    match taxgroup.map(|s| s.trim().to_lowercase()).as_deref() {
        Some("gymnosperms") => Some(":Gymnosperm"),
        Some("angiosperms") => Some(":Angiosperm"),
        Some("pteridophytes") => Some(":Pteridophyte"),
        _ => None,
    }
}

/// Formats a single `SpeciesRecord` into a Turtle block.
fn format_species_ttl(rec: &SpeciesRecord) -> Result<(String, String, String)> {
    let mut predicates: Vec<String> = Vec::new();

    // 1. rdf:type owl:Class
    predicates.push("rdf:type owl:Class".to_string());

    // 2. rdfs:subClassOf
    if let Some(superclass) = map_superclass(clean_opt(&rec.taxgroup)) {
        predicates.push(format!("rdfs:subClassOf {}", superclass));
    }

    // 3. skos:altLabel (Language-tagged common names + xsd:string differing scientific names)
    let mut alt_labels: Vec<String> = Vec::new();

    // @en: fia_common_name preferred, bwi_name_en fallback
    let en_name = clean_opt(&rec.fia_common_name).or_else(|| clean_opt(&rec.bwi_name_en));
    if let Some(en) = en_name {
        alt_labels.push(format!("\"{}\"@en", escape_ttl_string(en)));
    }

    // @de: bwi_name_de
    if let Some(de) = clean_opt(&rec.bwi_name_de) {
        alt_labels.push(format!("\"{}\"@de", escape_ttl_string(de)));
    }

    // @es: ifn_common_name
    if let Some(es) = clean_opt(&rec.ifn_common_name) {
        alt_labels.push(format!("\"{}\"@es", escape_ttl_string(es)));
    }

    // Differing scientific names as ^^xsd:string (deduplicated via BTreeSet)
    let canonical_sci = clean_opt(&rec.scientificname);
    let mut alt_scientific_names = BTreeSet::new();

    for candidate in [
        clean_opt(&rec.bwi_scientific),
        clean_opt(&rec.fia_scientific),
        clean_opt(&rec.ifn_scientific),
    ]
    .into_iter()
    .flatten()
    {
        if Some(candidate) != canonical_sci {
            alt_scientific_names.insert(candidate);
        }
    }

    for sci in alt_scientific_names {
        alt_labels.push(format!("\"{}\"^^xsd:string", escape_ttl_string(sci)));
    }

    if !alt_labels.is_empty() {
        // Align subsequent altLabels nicely under the first one
        let joined_alts = alt_labels.join(" ,\n                                                                 ");
        predicates.push(format!("skos:altLabel {}", joined_alts));
    }

    // 4. skos:prefLabel
    if let Some(pref) = canonical_sci {
        predicates.push(format!("skos:prefLabel \"{}\"", escape_ttl_string(pref)));
    }

    // 5. :hasAuthor
    if let Some(author) = clean_opt(&rec.authorship) {
        predicates.push(format!(":hasAuthor \"{}\"", escape_ttl_string(author)));
    }

    // Assemble final subject block
    let iri = format!("<https://www.catalogueoflife.org/data/taxon/{}>", rec.id.trim());
    let indent = " ".repeat(iri.len() + 1);

    let mut out = String::new();
    writeln!(
        out,
        "{} {} .\n",
        iri,
        predicates.join(&format!(" ;\n{}", indent))
    )?;

    Ok((out, 
        odba_species_entries(&rec.bwi_all_codes, &rec.fia_all_codes, &rec.id), 
        odba_bwi_single_angle_count_species(&rec.bwi_all_codes, &rec.id)
    ))
}


fn odba_species_entries(bwi_codes: &Option<Vec<i32>>, 
                        fia_codes: &Option<Vec<i32>>, 
                        id: &str) -> String {
    let empty = vec![];
    let bwi_codes = if let Some(content) = bwi_codes { content } else { &empty };
    let fia_codes = if let Some(content) = fia_codes { content } else { &empty };
    let bwi_codes : String = bwi_codes.iter()
        .map(|i| i.to_string())
        .collect::<Vec<_>>()
        .join(", ");
    let fia_codes : String = fia_codes.iter()
        .map(|i| i.to_string())
        .collect::<Vec<_>>()
        .join(", ");

    
    let mut bwi_string = if !bwi_codes.is_empty() {
        format!("
mappingId	bwi-tree-col-{id}
target		d:Species/Tree/bwi/{{cluster_name}}_{{plot_name}}_{{implementation}}_{{tree_number}} a col:6WHCL ; :isSpeciesOf d:Tree/bwi/{{cluster_name}}_{{plot_name}}_{{implementation}}_{{tree_number}} . 
source		select cluster_name, plot_name, implementation, tree_number
			from inventory_archive.tree t 
			where t.tree_species in ({bwi_codes});

") 
    } else {
        String::new()
    };

    let fia_string = if !fia_codes.is_empty() { 
        format!("
mappingId	fia-tree-col-{id}
target		d:Species/Tree/fia/{{statecd}}_{{unitcd}}_{{countycd}}_{{plot}}_{{subp}}_{{tree}} a col:6WHCL ; :isSpeciesOf d:Tree/fia/{{statecd}}_{{unitcd}}_{{countycd}}_{{plot}}_{{subp}}_{{tree}} . 
source		select id, 
			from fia.tree t 
			where t.spcd in ({fia_codes});
") 
    }  else { 
        String::new()
    };       
    bwi_string.push_str(&fia_string);    
    bwi_string
}


struct BWIAngleCountVariant<'a> {
    reflection_class : &'a str, 
    reflection_name : &'a str,
    reflection_not : &'a str, 
    stocking_class : &'a str,
    stocking_name : &'a str, 
    stocking_code : i32,             
}


fn odba_bwi_angle_count_single_variant(bwi_codes: &str,
                                id: &str, 
                                BWIAngleCountVariant { 
                                    reflection_class,
                                    reflection_name,
                                    reflection_not,
                                    stocking_class,
                                    stocking_name,
                                    stocking_code }: BWIAngleCountVariant) -> String {

    format!("\
mappingId	bwi-single-angle-count-{stocking_name}-{reflection_name}-col-{id}
target		d:SingleAngleCountSample/bwi/structure_gt4m/{{cluster_name}}_{{plot_name}}_{{implementation}}_{{inv_year}}_{stocking_name}_{reflection_name}_col_{id} a :SingleAngleCountSample ; :inYear {{inv_year}} ; :hasBasalAreaFactor :basalAreaFactor{{baf}}M2-PER-HA ; :isSubsetOf d:AggregateAngleCountSample/bwi/structure_gt4m/{{cluster_name}}_{{plot_name}}_{{implementation}}_{{inv_year}} ;:describedBy :bwi ; geo:sfWithin d:PlotSubArea/bwi/{{cluster_name}}_{{plot_name}}_{{implementation}}_{{inv_year}} ; :hasCount  d:Count/bwi/structure_gt4m/{{cluster_name}}_{{plot_name}}_{{implementation}}_{{inv_year}}_{stocking_name}_{reflection_name}_col_{id}  . d:Species/SingleAngleCountSample/bwi/structure_gt4m/{{cluster_name}}_{{plot_name}}_{{implementation}}_{{inv_year}}_{stocking_name}_{reflection_name}_col_{id} a col:{id} ; :isSpeciesOf d:SingleAngleCountSample/bwi/structure_gt4m/{{cluster_name}}_{{plot_name}}_{{implementation}}_{{inv_year}}_{stocking_name}_{reflection_name}_col_{id} ; :inYear {{inv_year}} . d:ReflectionStatus/SingleAngleCountSample/bwi/structure_gt4m/{{cluster_name}}_{{plot_name}}_{{implementation}}_{{inv_year}}_{stocking_name}_{reflection_name}_col_{id} a :{reflection_class} ; :isReflectionStatusOf d:SingleAngleCountSample/bwi/structure_gt4m/{{cluster_name}}_{{plot_name}}_{{implementation}}_{{inv_year}}_{stocking_name}_{reflection_name}_col_{id} ; :inYear {{inv_year}} . d:StockingStorey/SingleAngleCountSample/bwi/structure_gt4m/{{cluster_name}}_{{plot_name}}_{{implementation}}_{{inv_year}}_{stocking_name}_{reflection_name}_col_{id} a bwi:{stocking_class} ;bwi:isStockingStoreyOf d:SingleAngleCountSample/bwi/structure_gt4m/{{cluster_name}}_{{plot_name}}_{{implementation}}_{{inv_year}}_{stocking_name}_{reflection_name}_col_{id} ; :inYear {{inv_year}} . d:Count/bwi/structure_gt4m/{{cluster_name}}_{{plot_name}}_{{implementation}}_{{inv_year}}_{stocking_name}_{reflection_name}_col_{id} a :Count ; qudt:value {{cnt}}^^xsd:integer ; :inYear {{inv_year}} .
source		select p.cluster_name, p.plot_name, p.\"implementation\",
                        p.inv_year, p.trees_greater_4meter_basal_area_factor baf,
			p.trees_greater_4meter_mirrored,  sgm.count as cnt
			from inventory_archive.plot p
			join inventory_archive.structure_gt4m sgm 
			on sgm.plot_id = p.id 
			where sgm.tree_species in ({bwi_codes}) and 
			      sgm.stock_layer = {stocking_code} and 
			      {reflection_not} sgm.is_mirrored ;\n\n")
}

fn odba_bwi_single_angle_count_species(bwi_codes: &Option<Vec<i32>>,
                                       id: &str) -> String {
    // early exits
    let mut result = String::new(); 
    if bwi_codes.is_none() { return result; }
    let bwi_codes = bwi_codes.as_ref().unwrap();
    if bwi_codes.is_empty() {return result; }
    let bwi_codes : String = bwi_codes.iter()
        .map(|i| i.to_string())
        .collect::<Vec<_>>()
        .join(", ");
    // create the variants 
    let variants = vec![
        BWIAngleCountVariant{
            reflection_class : ":Reflected", 
            reflection_name : "reflected",
            reflection_not : "", 
            stocking_class : "bwi:MainStocking",
            stocking_name : "main_stocking", 
            stocking_code : 1,             
        }, 
        BWIAngleCountVariant{
            reflection_class : ":NonReflected", 
            reflection_name : "nonreflected",
            reflection_not : "not", 
            stocking_class : "bwi:MainStocking",
            stocking_name : "main_stocking", 
            stocking_code : 1,             
        },
        BWIAngleCountVariant{
            reflection_class : ":Reflected", 
            reflection_name : "reflected",
            reflection_not : "", 
            stocking_class : "bwi:ResidualStocking",
            stocking_name : "residual_stocking", 
            stocking_code : 3,             
        }, 
        BWIAngleCountVariant{
            reflection_class : ":NonReflected", 
            reflection_name : "nonreflected",
            reflection_not : "not", 
            stocking_class : "bwi:ResidualStocking",
            stocking_name : "residual_stocking", 
            stocking_code : 3,             
        },
        BWIAngleCountVariant{
            reflection_class : ":Reflected", 
            reflection_name : "reflected",
            reflection_not : "", 
            stocking_class : "bwi:ConsideredInSampleOfTreesLower4m",
            stocking_name : "considered_lower4m", 
            stocking_code : 9,             
        }, 
        BWIAngleCountVariant{
            reflection_class : ":NonReflected", 
            reflection_name : "nonreflected",
            reflection_not : "not", 
            stocking_class : "bwi:ConsideredInSampleOfTreesLower4m",
            stocking_name : "considered_lower4m", 
            stocking_code : 9,             
        }


    ];
    
    for variant in variants {
        result.push_str(&odba_bwi_angle_count_single_variant(
            &bwi_codes, id, variant).as_str());
    }        
    result
}



#[tokio::main]
async fn main() -> Result<()> {
    // 1. Connect to PostgreSQL
    let (client, _) = connect_crossnfi().await
        .map_err(anyhow::Error::from_boxed)?;

    // 2. Query rows where `id` is present (required to form a valid CoL IRI)
    let query = r#"
        SELECT
            id,
            scientificname,
            authorship,
            taxgroup,
            bwi_scientific,
            bwi_name_de,
            bwi_name_en,
            bwi_all_codes, 
            fia_scientific,
            fia_common_name,
            fia_all_codes,
            ifn_scientific,
            ifn_common_name
        FROM cnfi.species
        WHERE id IS NOT NULL AND trim(id) <> ''
        ORDER BY id ASC
    "#;

    let rows = client
        .query(query, &[])
        .await
        .context("Failed to execute species query")?;

    // 3. Build Turtle document in memory
    let mut ttl_buffer = String::new();
    ttl_buffer.push_str(
        "@prefix : <https://www.easi.uni-bayreuth.de/crossnfi#> .\n\
         @prefix owl: <http://www.w3.org/2002/07/owl#> .\n\
         @prefix rdf: <http://www.w3.org/1999/02/22-rdf-syntax-ns#> .\n\
         @prefix rdfs: <http://www.w3.org/2000/01/rdf-schema#> .\n\
         @prefix skos: <http://www.w3.org/2004/02/skos/core#> .\n\
         @prefix xsd: <http://www.w3.org/2001/XMLSchema#> .\n\n",
    );

    let mut odba_species_buffer = String::new();
    let mut odba_bwi_angle_buffer = String::new();

    let mut count = 0usize;
    for row in rows {
        let record = SpeciesRecord::try_from(row)?;
        let (ttl_block, odba_species_block, odba_bwi_angle_block) = format_species_ttl(
            &record)?;
        ttl_buffer.push_str(&ttl_block);
        odba_species_buffer.push_str(&odba_species_block);
        odba_bwi_angle_buffer.push_str(&odba_bwi_angle_block);
        count += 1;
    }

    // 4. Use xshell to manage directories, write the TTL file, and optionally validate
    let sh = Shell::new()?;
    let manifest_dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"));

    let output_file = manifest_dir.join("data/cnfi_create_species_owl_classes\
                                         /cnfi_species.odba_part");
    sh.write_file(&output_file, &odba_species_buffer)
        .context("Failed to write species odba file")?;

    let output_file = manifest_dir.join("data/cnfi_create_species_owl_classes\
                                             /cnfi_bwi_angle_count.odba_part");
    sh.write_file(&output_file, &odba_bwi_angle_buffer)
        .context("Failed to write bwi angle count odba file")?;


    let output_file = manifest_dir.join("data/cnfi_create_species_owl_classes\
                                         /cnfi_species.ttl");
    sh.write_file(&output_file, &ttl_buffer)
        .context("Failed to write TTL file")?;



    
    println!("Successfully wrote {} OWL classes to {:?}", count, output_file.as_path());

    // Optional: Validate generated Turtle syntax if `rapper` (Raptor RDF) is installed
    if cmd!(sh, "which rapper").ignore_status().read()?.trim().len() > 0 {
        println!("Validating Turtle syntax with rapper...");
        cmd!(sh, "rapper -i turtle -c {output_file}").run()?;
    }

    Ok(())
}
