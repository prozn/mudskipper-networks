use std::{env, fs, path::Path};
use training::{BATCH_SIZE, Config};

fn schedule(fit: &str, bytes: u64) -> Option<(usize, u16)> {
    let mut fields = fit.split_whitespace();
    let positions: usize = fields.next()?.parse().ok()?;
    let scale: u16 = fields.next()?.parse().ok()?;
    if fields.next().is_some()
        || !(10..=2000).contains(&scale)
        || (positions as u64).checked_mul(32)? != bytes
    {
        return None;
    }
    let batches = positions.checked_add(BATCH_SIZE / 2)? / BATCH_SIZE;
    (batches > 0).then_some((batches, scale))
}

pub fn run(name: &'static str, hidden: usize, dataset: &'static str) -> Result<(), String> {
    let mut args = env::args_os().skip(1);
    let plan = match (args.next(), args.next()) {
        (None, None) => false,
        (Some(flag), None) if flag == "--plan" => true,
        _ => return Err(format!("Usage: {name} [--plan]")),
    };
    let fit =
        fs::read_to_string(format!("{dataset}.fit")).map_err(|e| format!("{dataset}.fit: {e}"))?;
    let bytes = fs::File::open(dataset)
        .and_then(|f| f.metadata())
        .map_err(|e| format!("{dataset}: {e}"))?
        .len();
    let (batches, scale) = schedule(&fit, bytes)
        .ok_or_else(|| format!("Invalid fit or unexpected size for {dataset}"))?;
    let config = Config {
        name,
        hidden,
        dataset,
        superbatches: 40,
        batches_per_superbatch: batches,
        eval_scale: f32::from(scale),
        wdl: 0.40,
    };
    println!(
        "{name}: {} positions, scale {scale}, {} × {batches} batches of {BATCH_SIZE}, {} updates",
        bytes / 32,
        config.superbatches,
        config.superbatches * batches
    );
    println!(
        "Hidden width {}, expected quantised.bin size {} bytes",
        config.hidden,
        training::quantised_len(config.hidden)
    );
    if !plan {
        for step in [10, 20, 30, 40] {
            let path = format!("checkpoints/{name}-{step}");
            if Path::new(&path).exists() {
                return Err(format!("Refusing to overwrite {path}"));
            }
        }
        config.train();
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::schedule;

    #[test]
    fn rounds_half_a_batch_up() {
        assert_eq!(schedule("24575 128", 24575 * 32), Some((1, 128)));
        assert_eq!(schedule("24576 130\n", 24576 * 32), Some((2, 130)));
    }

    #[test]
    fn rejects_mismatched_or_invalid_fits() {
        for fit in ["16383 128", "16384 0", "16384", "16384 128 extra"] {
            assert_eq!(schedule(fit, 16384 * 32), None);
        }
        assert_eq!(schedule("0 128", 0), None);
    }
}
