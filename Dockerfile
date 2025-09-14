# SPDX-FileCopyrightText: 2024 - 2025 Ali Sajid Imami
#
# SPDX-License-Identifier: Apache-2.0
# SPDX-License-Identifier: MIT

# This Dockerfile is used to build a Docker image for the aaprop project
# The image is built in two stages:
# 1. The first stage uses the official Rust image as the builder image
#    It builds the Rust project and creates a binary
# 2. The second stage uses the official Debian image as the base image
#    It copies the binary from the builder image and sets it as the entry point of the container

# Use the official Rust image as the builder image
# Use the 1.85.1 version of the Rust image since it's the MSRV (Minimum Supported Rust Version) for the aaprop project
FROM rust:1.85.1 AS builder

# Set the working directory in the builder image to /usr/src
WORKDIR /usr/src

# Create a new Rust project named aaprop
RUN USER=root cargo new alincs

# Change the working directory to the aaprop directory
WORKDIR /usr/src/alincs

# Create the directory structure to support the Cargo.toml
RUN mkdir -p ./src/{alincs,lib}
RUN rm ./src/main.rs

# Use HEREDOCs to create the minimal files
COPY <<EOF src/alincs/main.rs
fn main() {
    println!("Hello, world!");
}
EOF

COPY <<EOF src/lib/lib.rs
pub fn add(left: u64, right: u64) -> u64 {
    left + right
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn it_works() {
        let result = add(2, 2);
        assert_eq!(result, 4);
    }
}
EOF

# Copy the Cargo.toml and Cargo.lock files to the aaprop directory
COPY Cargo.toml Cargo.lock ./

# Build the Rust project
# This step is done separately to take advantage of Docker's layer caching
# Any changes in the source code will not invalidate the cached dependencies
RUN cargo build  --release

# Remove the auto-generated main.rs file
# This file will be replaced with the actual source code
RUN rm -rfv src/*

# Remove the auto-generated binary and dependencies
# These will be replaced with the actual binary and dependencies
RUN rm -rfv target/release/deps/alincs*
RUN rm -rfv target/release/deps/libalincs*

# Add the actual source code to the src directory
ADD src src

# Build the Rust project with the actual source code
RUN cargo build --lib --release --verbose 2>&1
RUN cargo build --bin alincs-server --release --locked
# RUN cargo build --release --locked

# Use the official distroless image as the base image
FROM gcr.io/distroless/cc-debian12

# Copy the binary from the builder image to the base image
COPY --from=builder /usr/src/alincs/target/release/alincs-server /usr/local/bin/alincs-server

# Change the user to a non-root user for security
USER 1000
