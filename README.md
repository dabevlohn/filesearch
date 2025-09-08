# QuickWit File Indexing and Search Script

This repository contains a Bash script to index files on disk, extract their metadata using `recollq`, prepare the data in JSONL format, ingest it into QuickWit search engine, and query QuickWit's REST API for searching files by specified parameters.

***

## Features

- Index files on disk recursively using `recollindex` and `recollq`
- Extract file type, path, summary, and size metadata
- Convert metadata output to JSONL format compatible with QuickWit ingestion
- Configure and create a QuickWit index
- Ingest the JSONL metadata into QuickWit
- Perform file searches over QuickWit REST API using file type filters
- Cleanup by deleting the QuickWit index

***

## Prerequisites

- Linux or Unix-like OS
- QuickWit installed and accessible in the working directory
- Recoll installed (`recollindex` and `recollq` commands available)
- `jq` installed for JSON formatting output from API responses
- `curl` and standard Unix utilities (`grep`, `sed`, `bash`)

***

## Installation and Setup

1. **Install QuickWit**

Follow instructions from the [QuickWit GitHub repository](https://github.com/quickwit-oss/quickwit) to download and install QuickWit.

2. **Install Recoll**

Use your OS package manager, for example:

```bash
sudo apt install recoll
```

3. **Install jq**
```bash
sudo apt install jq
```

4. **Clone this repository**
```bash
git clone <repository_url>
cd <repository_directory>
```

5. **Make the script executable**
```bash
chmod +x index-files-and-search.sh
```


***

## Usage

Run the script providing the directory path to index as the first argument:

```bash
./index-files-and-search.sh 'my-term'
```

The script will execute the following steps:

1. Run `recollindex` to update the local Recoll index silently.
2. Use `recollq` to query all files under the specified directory (`-a $1`).
3. Filter and process the `recollq` output to JSONL suitable for QuickWit ingestion (`files.jsonl`).
4. Create QuickWit index configuration `file-index.yaml`.
5. Create a new QuickWit index and ingest the `files.jsonl` file.
6. Perform example searches on the QuickWit REST API to find files by MIME type (`application/pdf`, `audio/ogg`).
7. Optionally deletes the QuickWit index after the testing.

***

## REST API Search Examples

You can manually query the QuickWit REST API as follows (assuming QuickWit server runs on `localhost:7280`):

- Search PDF files:

```bash
curl -ks 'http://localhost:7280/api/v1/file-index/search/?query=ftype:application/pdf' | jq
```

- Search OGG audio files:

```bash
curl -ks 'http://localhost:7280/api/v1/file-index/search/?query=ftype:audio/ogg' | jq
```

- Delete the QuickWit index:

```bash
curl -XDELETE 'http://localhost:7280/api/v1/indexes/file-index' > /dev/null 2>&1
```


***

## Configuration Details

The QuickWit index is configured with a simple dynamic document mapping in `file-index.yaml`:

```yaml
version: 0.7
index_id: file-index
doc_mapping:
  mode: dynamic
indexing_settings:
  commit_timeout_secs: 30
```

***

## Troubleshooting

- Ensure that the QuickWit server is properly started and accessible on the expected port (`7280` by default).
- Verify that `recollindex` and `recollq` run without errors on the provided directory.
- Check if the JSONL file is correctly formatted before ingestion.
- Use `jq` to pretty-print and validate JSON API responses.

***

## License

MIT
