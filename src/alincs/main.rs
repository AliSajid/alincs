// SPDX-FileCopyrightText: 2023 - 2024 Ali Sajid Imami
//
// SPDX-License-Identifier: Apache-2.0
// SPDX-License-Identifier: MIT

mod cli;

use alincs_lib::create_router;
use clap::Parser;
use cli::Cli;
use tracing_subscriber::FmtSubscriber;

/// Main funciton
///
/// # Panics
/// Panics when doesn't run
#[tokio::main]
pub async fn main() {
    let subscriber = FmtSubscriber::builder()
        .with_max_level(tracing::Level::INFO)
        .finish();

    if tracing::subscriber::set_global_default(subscriber).is_err() {
        eprintln!("Failed to set subscriber");
        std::process::exit(3);
    }

    let cli = Cli::parse();

    let bind_addr = format!("{}:{}", cli.bind, cli.port);

    let router = create_router();

    let listener = match tokio::net::TcpListener::bind(&bind_addr).await {
        Ok(listener) => {
            let log_message = format!("Server started at http://{}", &bind_addr);
            tracing::info!(log_message);
            println!("{log_message}");
            listener
        }
        Err(e) => {
            let log_message = format!("Failed to start server: {e}");
            tracing::error!(log_message);
            eprintln!("{log_message}");
            std::process::exit(1);
        }
    };

    match axum::serve(listener, router).await {
        Ok(()) => {
            let log_message = format!("Listening on: http://{}", &bind_addr);
            tracing::info!(log_message);
            println!("{log_message}");
        }
        Err(e) => {
            let log_message = format!("Server error: {e}");
            tracing::error!(log_message);
            eprintln!("{log_message}");
            std::process::exit(2);
        }
    }
}
