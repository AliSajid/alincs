// SPDX-FileCopyrightText: 2024 - 2025 Ali Sajid Imami
//
// SPDX-License-Identifier: Apache-2.0
// SPDX-License-Identifier: MIT

use axum::{
    http::StatusCode,
    routing::get,
    Json,
    Router,
};
use serde::{
    Deserialize,
    Serialize,
};
use tracing::{
    event,
    instrument,
    Level,
};

pub fn lib_function() {
    println!("Hello, ALINCS_LIB!");
}

#[derive(Serialize, Deserialize, Debug)]
pub struct RootResponse {
    pub message: String,
}

#[derive(Serialize, Deserialize, Debug)]
pub struct ErrorResponse {
    pub error: String,
}

#[instrument]
#[expect(clippy::missing_errors_doc)]
pub async fn get_root() -> Result<(StatusCode, Json<RootResponse>), Json<ErrorResponse>> {
    event!(Level::INFO, "GET / called");
    let response = RootResponse {
        message: "Welcome to the Amino Acid API".to_string(),
    };
    event!(Level::DEBUG, "Response: {:?}", response);
    Ok((StatusCode::OK, Json(response)))
}

pub fn create_router() -> Router {
    Router::new().route("/", get(get_root))
}
