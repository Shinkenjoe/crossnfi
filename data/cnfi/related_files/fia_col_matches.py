import time
import pandas as pd
import requests

df = pd.read_csv("fia_species_not_found.csv")

# Clean trailing whitespace/newlines in existing entries (e.g., row 3)
df["col_scientific_name"] = df["col_scientific_name"].apply(
    lambda x: x.strip() if isinstance(x, str) else x
)

NON_TAXA = {"Tree unknown", "Tree evergreen", "Tree broadleaf", "Phaleria nisidai"}
# Phaleria nisidai is present on the col website, but not in the datadump
# Similar for 5R4MW, Quercus sinuata var. sinuata, but the fallback on 
# Quercus sinuata seems ok

# Manual normalization map for typos, gender mismatches, and orthographic variants
NORMALIZE_MAP = {
    "Citrus aurantifolia": "Citrus × aurantiifolia",
    "Leptospermum polygalifolim": "Leptospermum polygalifolium",
    "Howeia forsteriana": "Howea forsteriana",
    "Schefflera morototonii": "Schefflera morototoni",
    "Calophyllum neo-ebudicum": "Calophyllum neoebudicum",
    "Magnolia soulangiana": "Magnolia × soulangeana",
    "Schinus terebinthifolius": "Schinus terebinthifolia",
    "Astronidium subcordata": "Astronidium subcordatum",
    "Henriettea squamulosum": "Henriettea squamulosa",
    "Trema lamarckiana": "Trema lamarckianum",
    "Trema cannabina": "Trema cannabinum",
    "Trema micrantha": "Trema micranthum",
    "Trema orientalis": "Trema orientale",
    "Brachychiton populneum": "Brachychiton populneus",
    "Schizolobium parahybum": "Schizolobium parahyba",
    "Sapindus oahuense": "Sapindus oahuensis",
    "Semecarpus venenosa": "Semecarpus venenosus",
    "Xylosma congestum": "Xylosma congesta",
    "Acer platanoides x truncatum": "Acer platanoides",
    "Ravenia urbanii": "Ravenia urbani", 
    "Xylosma hawaiensis": "Xylosma hawaiense",
    "Psydrax odorata": "Psydrax odoratus", 
    "Citrus sinensis": "Citrus × aurantium", 
    "Citrus paradisi": "Citrus × aurantium",
    "Platanus hybrida": "Platanus occidentalis x orientalis", 
    "Casuarina litorea": "Casuarina equisetifolia subsp. equisetifolia", 
    "Syncarpia glomulifera" : "Syncarpia glomerulifera",
    "Bunchosia polystachia": "Bunchosia polystachya",
    "Quercus margarettiae": "Quercus margaretiae", 
    "Brunellia comocladiifolia": "Brunellia comocladifolia", 
    "Citrus aurantium": "Citrus × aurantium", 
    "Aleurites trisperma" : "Reutealis trisperma",
    "Caesalpinia kavaiensis" : "Mezoneuron kauaiense",
    "Ptychosperma macarthuri" : "Ptychosperma propinquum", 
    "Psychotria berteriana": "Palicourea berteroana", 
    "Erythrina berteriana" : "Erythrina berteroana",
    "Salix elaeagnos": "Salix eleagnos", 
    "Syzygium dealatum": "Syzygium dealbatum", 
    "Scyphiphora hydrophyllacea": "Scyphiphora hydrophylacea",
    "Citrus mitis" : "Citrus × microcarpa",
    "Rondeletia portoricensis" : "Rondeletia portoricencis",
    "Harpephyllum caffrum" : "Harpephyllum afrum", 
    "Cinnamomum burmannii": "Cinnamomum burmanni", 
    "Sloanea berteriana": "Sloanea berteroana", 
    "Horsfieldia nunu" : "Horsfieldia irya", 
    "Ziziphus taylorii" : "Ziziphus taylori", 
    "Platydesma spathulata" : "Melicope spathulata", 
    "Garcinia matsudai" : "Garcinia matsudae", 
    "Hyeronima clusioides" : "Hieronyma clusioides", 
    "Ptychococcus ledermannianus": "Ponapea ledermanniana", 
    "Ouratea littoralis" : "Ouratea litoralis", 
    "Alectryon macrococcus" : "Alectryon macrococcum", 
    "Populus canadensis" : "Populus × canadensis"
}
    

def query_col(fia_name: str):
    if fia_name in NON_TAXA:
        return None, None, None

    q = NORMALIZE_MAP.get(fia_name, fia_name)
    is_genus = q.endswith(" spp.")
    if is_genus:
        q = q[:-5].strip()

    url = "https://api.checklistbank.org/dataset/3LR/nameusage/search"
    params = {"q": q, "limit": 10}
    if is_genus:
        params["rank"] = "genus"

    resp = requests.get(url, params=params, timeout=15)
    resp.raise_for_status()
    results = resp.json().get("result", [])
    if not results:
        return None, None, None

    # Prefer accepted taxon match; follow accepted link if top hit is a synonym
    hit = results[0]
    usage = hit.get("usage", {})
    if usage.get("status") in {"synonym", "ambiguous synonym", "misapplied"} and "accepted" in usage:
        acc = usage["accepted"]
        col_id = acc["id"]
        col_name = acc["name"]["scientificName"]
    else:
        col_id = hit["id"]
        col_name = usage["name"]["scientificName"]

    return col_name, col_id, f"https://www.catalogueoflife.org/data/taxon/{col_id}"

for idx, row in df.iterrows():
    if pd.notna(row["col_identifier"]):
        continue
    name, cid, addr = query_col(row["fia_scientific_name"])
    df.at[idx, "col_scientific_name"] = name
    df.at[idx, "col_identifier"] = cid
    df.at[idx, "col_address"] = addr
    time.sleep(0.15)  # polite rate limiting

df.to_csv("fia_species_matched.csv", index=False)
print("Unmatched remaining:", df[df["col_identifier"].isna()]["fia_scientific_name"].tolist())
