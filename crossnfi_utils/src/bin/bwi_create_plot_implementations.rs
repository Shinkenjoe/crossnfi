use crossnfi_utils::{TableNames, connect_crossnfi,implementation_identification};

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error + Send  + Sync + 'static>> {
    let (client, _conn_handle) =  connect_crossnfi().await?;
    let table_names = TableNames {
        schema_name : "inventory_archive".to_string(),
        table_name : "plot".to_string(), 
        cluster_columns : vec!["cluster_name".to_string()], 
        plot_column : Some("plot_name".to_string()),
        year_column : Some("inv_year".to_string()), 
        source_columns : vec!["marker_status".to_string()],
    };
    implementation_identification(&client, table_names, vec![4]).await?;
    
    let drop_crate_tree_implementation = "alter table inventory_archive.tree 
                          drop column if exists \"implementation\",
                          add column \"implementation\" integer;"
    let copy_to_tree =   "update inventory_archive.tree t
                         set implementation = p.\"implementation\"
                         from  inventory_archive.plot p 
                         where t.plot_id = p.id;";

    client.execute(drop_crate_tree_implementation, &[]).await?;
    client.execute(copy_to_tree, &[]).await?;
    Ok(())
}
