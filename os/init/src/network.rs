use futures::TryStreamExt;
use rtnetlink::new_connection;
use rtnetlink::packet_route::link::LinkAttribute::IfName;

pub async fn netty() -> Result<(), Box<dyn std::error::Error>> {
    let (connection, handle, _) = new_connection()?;
    let _ = tokio::spawn(connection);

    let mut links = handle.link().get().execute();

    while let Some(link) = links.try_next().await? {
        let index = link.header.index;

        let name = link.attributes.iter().find_map(|attr| {
            if let IfName(name) = attr {
                Some(name.clone())
            } else {
                None
            }
        });
        println!("interface {}: {:?}", index, name);
    }

    Ok(())
}