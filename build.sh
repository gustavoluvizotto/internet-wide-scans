#!/usr/bin/env bash

echo "BUILDING ALLOWLIST IMAGE..."
docker build -f=Dockerfile.allowlist -t allowlist .

echo "BUILDING ZMAP IMAGE..."
docker build -f=Dockerfile.zmap -t zmap .

