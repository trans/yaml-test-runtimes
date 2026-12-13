use alloc::borrow::Cow;
use alloc::boxed::Box;
use alloc::vec::Vec;
use std::collections::BTreeMap;
use std::io::{self, Write};

use crate::libyaml::parser::{Anchor, Event, Parser, ScalarStyle};
use crate::libyaml::tag::Tag;

/// Write parser events in YAML Test Suite format.
pub fn write_test_suite_events(
    input: Vec<u8>,
    out: &mut impl Write,
) -> Result<(), Box<dyn std::error::Error>> {
    let mut parser = Parser::new(Cow::Owned(input));
    let mut anchors = BTreeMap::new();
    let mut next_anchor = 1;

    loop {
        let (event, _) = parser.next().map_err(|error| {
            io::Error::new(io::ErrorKind::InvalidData, alloc::format!("{error}"))
        })?;
        match event {
            Event::StreamStart => writeln!(out, "+STR")?,
            Event::StreamEnd => {
                writeln!(out, "-STR")?;
                return Ok(());
            }
            Event::DocumentStart => {
                anchors.clear();
                writeln!(out, "+DOC")?;
            }
            Event::DocumentEnd => writeln!(out, "-DOC")?,
            Event::SequenceStart(node) => {
                write!(out, "+SEQ")?;
                write_properties(out, node.anchor, node.tag, &mut anchors, &mut next_anchor)?;
                writeln!(out)?;
            }
            Event::SequenceEnd => writeln!(out, "-SEQ")?,
            Event::MappingStart(node) => {
                write!(out, "+MAP")?;
                write_properties(out, node.anchor, node.tag, &mut anchors, &mut next_anchor)?;
                writeln!(out)?;
            }
            Event::MappingEnd => writeln!(out, "-MAP")?,
            Event::Scalar(node) => {
                write!(out, "=VAL")?;
                write_properties(out, node.anchor, node.tag, &mut anchors, &mut next_anchor)?;
                let style = match node.style {
                    ScalarStyle::Plain => ':',
                    ScalarStyle::SingleQuoted => '\'',
                    ScalarStyle::DoubleQuoted => '"',
                    ScalarStyle::Literal => '|',
                    ScalarStyle::Folded => '>',
                };
                write!(out, " {style}")?;
                for ch in std::str::from_utf8(&node.value)?.chars() {
                    match ch {
                        '\\' => write!(out, r"\\")?,
                        '\n' => write!(out, r"\n")?,
                        '\r' => write!(out, r"\r")?,
                        '\u{8}' => write!(out, r"\b")?,
                        '\t' => write!(out, r"\t")?,
                        '\0' => write!(out, r"\0")?,
                        _ => write!(out, "{ch}")?,
                    }
                }
                writeln!(out)?;
            }
            Event::Alias(anchor) => {
                let id = anchors.get(&anchor).ok_or_else(|| {
                    io::Error::new(io::ErrorKind::InvalidData, "alias refers to an unknown anchor")
                })?;
                writeln!(out, "=ALI *{id}")?;
            }
        }
    }
}

fn write_properties(
    out: &mut impl Write,
    anchor: Option<Anchor>,
    tag: Option<Tag>,
    anchors: &mut BTreeMap<Anchor, usize>,
    next_anchor: &mut usize,
) -> Result<(), Box<dyn std::error::Error>> {
    if let Some(anchor) = anchor {
        write!(out, " &{next_anchor}")?;
        anchors.insert(anchor, *next_anchor);
        *next_anchor += 1;
    }
    if let Some(tag) = tag {
        write!(out, " <{}>", std::str::from_utf8(&tag)?)?;
    }
    Ok(())
}
