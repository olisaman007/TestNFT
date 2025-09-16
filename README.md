

# Test NFT Contract

A simple **SIP-009 non-fungible token (NFT) contract** designed for **marketplace testing** and basic experimentation with NFTs on the Stacks blockchain. This implementation supports minting, transferring, and retrieving metadata for NFTs, while keeping the contract lightweight for testing purposes.

## Features

* **SIP-009 compliant** NFT implementation.
* **Minting**: Only the contract owner can mint new NFTs.
* **Transfer**: Token owners can transfer NFTs to other principals.
* **Metadata storage**: Each NFT stores `name`, `description`, and `image` fields.
* **Read functions** to query ownership, metadata, and last token ID.
* **Test-friendly design** for NFT marketplace and dApp development.

## Contract Overview

### Constants

* `CONTRACT_OWNER` → Contract deployer (only allowed to mint).
* `ERR_OWNER_ONLY` → Error returned when a non-owner tries to mint.
* `ERR_NOT_TOKEN_OWNER` → Error returned when a non-owner attempts transfer.
* `ERR_TOKEN_NOT_FOUND` → Error when querying a non-existent token.

### Data Structures

* **NFT Definition** → `test-nft` (non-fungible-token uint).
* **last-token-id** → Stores the most recently minted token ID.
* **token-metadata** → Maps each token ID to `{ name, description, image }`.

### Public Functions

#### `mint (recipient principal, name string-ascii, description string-ascii, image string-ascii)`

Mints a new NFT to the specified recipient with metadata.

* Only callable by the contract owner.
* Returns the new `token-id`.

#### `transfer (token-id uint, sender principal, recipient principal)`

Transfers ownership of an NFT from `sender` to `recipient`.

* Callable only by the current token owner.

### Read-Only Functions

#### `get-last-token-id`

Returns the most recently minted token ID.

#### `get-token-uri (token-id uint)`

Returns a sample metadata URI (currently fixed as `"https://example.com/nft-metadata.json"`).

#### `get-owner (token-id uint)`

Returns the owner of the given token ID.

#### `get-token-metadata (token-id uint)`

Returns the metadata `{ name, description, image }` for a given token.

## Example Usage

```clarity
;; Mint a new NFT
(contract-call? .test-nft mint 'ST123... "Test NFT" "Sample description" "https://image-link.com/nft.png")

;; Transfer NFT with token-id u1
(contract-call? .test-nft transfer u1 'ST123... 'ST456...)

;; Get metadata of NFT with token-id u1
(contract-call? .test-nft get-token-metadata u1)
```

## Notes

* This contract is **intended for testing purposes** and not for production use.
* Metadata URI (`get-token-uri`) is fixed to a sample URL for simplicity.
* Extendable for real-world NFT marketplaces or dApps.

