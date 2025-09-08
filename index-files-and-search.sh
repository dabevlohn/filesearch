#!/bin/bash

#recollindex > /dev/null 2>&1

# Create JSONL
recollq -a $1 | grep bytes | \
    sed -e "s/^\([^]]*\)\s\[file:\/\/\([^]]*\)\]\s\[\([^]]*\)\]\s\(.*\)\sbytes/{\"ftype\":\"\1\",\"fpath\":\"\2\",\"summary\":\"\3\",\"bytes\":\4}/" > files.jsonl

# Create the index config file.
cat << EOF > file-index.yaml
version: 0.7
index_id: file-index
doc_mapping:
  mode: dynamic
indexing_settings:
  commit_timeout_secs: 30
EOF

# Create index
./quickwit index create --index-config file-index.yaml > /dev/null 2>&1

# Ingest data
./quickwit index ingest --index file-index --input-path ./files.jsonl --force > /dev/null 2>&1

# Search
curl -ks 'http://localhost:7280/api/v1/file-index/search/?query=ftype:application/pdf' | jq -r .hits[].fpath
curl -ks 'http://localhost:7280/api/v1/file-index/search/?query=ftype:text/plain' | jq -r .hits[].fpath
curl -ks 'http://localhost:7280/api/v1/file-index/search/?query=ftype:text/markdown' | jq -r .hits[].fpath
curl -ks 'http://localhost:7280/api/v1/file-index/search/?query=ftype:audio/ogg' | jq -r .hits[].fpath
curl -ks 'http://localhost:7280/api/v1/file-index/search/?query=ftype:audio/flac' | jq -r .hits[].fpath
curl -ks 'http://localhost:7280/api/v1/file-index/search/?query=ftype:audio/mp3' | jq -r .hits[].fpath
curl -ks 'http://localhost:7280/api/v1/file-index/search/?query=ftype:audio/mp4' | jq -r .hits[].fpath

# Delete index
curl -XDELETE 'http://localhost:7280/api/v1/indexes/file-index' > /dev/null 2>&1

