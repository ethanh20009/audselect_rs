use anyhow::{Context, Result, anyhow, bail};
use inquire::Select;
use serde_json::Value;
use std::{collections::HashMap, fmt::Display, process::Command};

use serde::Deserialize;

#[derive(Debug, Deserialize)]
struct PipewireNode {
    id: u32,
    info: NodeInfo,
}

#[derive(Debug, Deserialize)]
struct NodeInfo {
    props: NodeProperties,
}

#[derive(Debug, Deserialize)]
struct NodeProperties {
    #[serde(rename = "node.description")]
    description: Option<String>,
    #[serde(rename = "media.class")]
    media_class: Option<String>,
}

#[derive(Debug)]
pub struct AudioSink {
    pub id: u32,
    pub name: String,
}

impl Display for AudioSink {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "{}", self.name)
    }
}

/// Uses `pw-dump` to get a programmatic list of all audio sinks.
fn get_sinks() -> Result<Vec<AudioSink>> {
    // Execute the `pw-dump` command to get nodes in JSON format
    let output = Command::new("pw-dump").arg("Node").output()?;

    if !output.status.success() {
        let err = String::from_utf8_lossy(&output.stderr);
        return Err(anyhow!("pw-dump command failed: {}", err));
    }

    let nodes: Vec<PipewireNode> = serde_json::from_slice(&output.stdout)?;

    let sinks = nodes
        .into_iter()
        .filter_map(|node| {
            let name = node.info.props.description?;
            node.info.props.media_class.and_then(|class| {
                if class == "Audio/Sink" {
                    Some(())
                } else {
                    None
                }
            })?;
            Some(AudioSink { id: node.id, name })
        })
        .collect();

    Ok(sinks)
}

fn set_default_sink(id: u32) -> Result<()> {
    Command::new("wpctl")
        .arg("set-default")
        .arg(id.to_string())
        .output()?;

    Ok(())
}

fn main() -> Result<()> {
    let sinks = get_sinks().context("Failed to get sinks")?;

    let output_result = Select::new("Select Default Audio Output", sinks)
        .with_vim_mode(true)
        .prompt();

    let response = match output_result {
        Ok(response) => response,
        Err(err) => match err {
            inquire::InquireError::OperationCanceled => return Ok(()),
            err => bail!(err),
        },
    };

    set_default_sink(response.id)?;

    Ok(())
}
