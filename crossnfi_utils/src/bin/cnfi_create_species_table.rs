use crossnfi_utils::{connect_crossnfi, read_config_parameters, Config};
use std::path::{PathBuf};
use xshell::{Shell, cmd};
use anyhow::{Result, Error};

#[tokio::main]
async fn main() -> Result<()> {
    let config = read_config_parameters();
    let (client, _) = connect_crossnfi().await
        .map_err(Error::from_boxed)?;    
    let manifest_dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let base = manifest_dir.join("data/cnfi_create_species_table/");    
    let sh = Shell::new()?;
    sh.change_dir(&base);

    // /* comment out block to not reimport col
    // drop  schema, create schema 
    let schema_creation = sh.read_file(base.join("cnfi_schema.sql"))?;
    for command in schema_creation.split(";") {
        client.execute(command, &[]).await?;
    }
    // */

    let load_files = vec![
        // comment out next line to not reimport col
        "species_list_col.load", "col_vernacular_names.load", 
        "especies_españa.load",         "species_list_fia.load", 
        "fia_matches_corrections.load", "ifn_corrections.load", 

    ];

    for name in load_files  {
        let path = base.join(name);
        load_pg(&sh, path.as_path(), &config)?;
    }
    let create_species_table_sql = sh.read_file(base.join("create_cnfi_species_table.sql"))?;
    for command in create_species_table_sql.split(";") {
        eprintln!("{command}");
        client.execute(command, &[]).await?;
    }
    Ok(())
}

fn load_pg<P>(sh : &Shell,   path: P, config: &Config) -> Result<()>
where P: AsRef<std::path::Path> {
    let cmd_path = std::path::Path::new("./current.load");
    let load_col = sh.read_file(&path)?
        .replace("DBNAME", config.database.as_str())
        .replace("PATH_TO_FILE", config.data_folder.as_str());
    sh.write_file(cmd_path, load_col)?;
    cmd!(sh, "pgloader {cmd_path}").run()?;
    sh.remove_path(cmd_path)?;
    Ok(())
}
