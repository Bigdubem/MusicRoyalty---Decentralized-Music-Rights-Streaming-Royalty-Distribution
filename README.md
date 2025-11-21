# MusicRoyalty - Decentralized Music Rights & Streaming Royalty Distribution

A blockchain-based platform for transparent music streaming royalty management, collaborative rights tracking, and automated revenue distribution on the Stacks blockchain.

## Overview

MusicRoyalty revolutionizes the music industry by providing artists with a transparent, tamper-proof system for tracking streams and distributing royalties. The platform enables fair compensation for all contributors through smart contract-enforced royalty splits and immutable streaming records.

## Key Features

### For Artists
- **Track Registration**: Upload music metadata with IPFS hash references
- **Royalty Management**: Track earnings per stream with complete transparency
- **Collaborator Management**: Add producers, featured artists, and contributors with custom royalty splits
- **Revenue Analytics**: Access detailed statistics on streams and earnings
- **Track Control**: Activate or deactivate tracks as needed

### For Collaborators
- **Fair Revenue Sharing**: Receive guaranteed royalty splits based on contribution
- **Role Definition**: Clearly defined roles (producer, featured artist, songwriter, etc.)
- **Earnings Tracking**: Monitor individual earnings per track
- **Automated Distribution**: Royalties calculated and tracked automatically

### For Listeners
- **Stream Tracking**: Every play recorded on-chain for transparency
- **Support Artists**: Direct contribution to artist revenue with each stream
- **Listening History**: Blockchain-verified streaming records

### Platform Features
- **Transparent Royalties**: All payments tracked on-chain
- **Collaborative Rights**: Support for up to 10 collaborators per track
- **IPFS Integration**: Decentralized music file storage
- **Stream Verification**: Tamper-proof play count records
- **Flexible Splits**: Customizable royalty percentages per collaborator

## Smart Contract Functions

### Public Functions

#### Artist Functions

**register-track**
```clarity
(register-track (title (string-ascii 128)) 
                (ipfs-hash (string-ascii 64)) 
                (duration uint)
                (collaborator-list (list 10 {addr: principal, role: (string-ascii 32), split: uint})))
```
Registers a new music track with metadata and initial collaborators.
- Parameters: Track title, IPFS content hash, duration in seconds, collaborator list
- Returns: Unique track ID
- Stores: Track metadata, release date, initial streaming stats

**add-collaborator**
```clarity
(add-collaborator (track-id uint) 
                  (collaborator principal) 
                  (role (string-ascii 32)) 
                  (split uint))
```
Adds a new collaborator to an existing track.
- Authorization: Track artist only
- Royalty Split: 0-100 (percentage)
- Roles: Producer, featured artist, songwriter, engineer, etc.

**update-royalty-split**
```clarity
(update-royalty-split (track-id uint) 
                      (collaborator principal) 
                      (new-split uint))
```
Updates the royalty percentage for a specific collaborator.
- Authorization: Track artist only
- Validation: Split must be ≤ 100
- Updates: Collaborator's share percentage

**remove-collaborator**
```clarity
(remove-collaborator (track-id uint) (collaborator principal))
```
Removes a collaborator from a track's royalty distribution.
- Authorization: Track artist only
- Effect: Deletes collaborator record

**update-track-status**
```clarity
(update-track-status (track-id uint) (active bool))
```
Activates or deactivates a track for streaming.
- Authorization: Track artist only
- Effect: Controls whether track can be streamed

**claim-royalties**
```clarity
(claim-royalties (track-id uint))
```
Allows artists and collaborators to claim accumulated royalties.
- Available to: Track artist and all collaborators
- Calculates: Share based on royalty splits

#### Listener Functions

**stream-track**
```clarity
(stream-track (track-id uint))
```
Records a track stream and distributes royalty payment.
- Royalty per stream: 1,000 base units
- Updates: Stream count, earnings, platform statistics
- Creates: Immutable stream record

#### Platform Functions

**distribute-stream-royalty**
```clarity
(distribute-stream-royalty (stream-id uint))
```
Distributes accumulated royalties to artist from a specific stream.
- Updates: Artist statistics and earnings
- Tracks: Total artist earnings across all tracks

### Read-Only Functions

**get-track**
```clarity
(get-track (track-id uint))
```
Retrieves complete track information including metadata and statistics.

**get-artist-stats**
```clarity
(get-artist-stats (artist principal))
```
Returns cumulative statistics for an artist across all tracks.

**get-collaborator**
```clarity
(get-collaborator (track-id uint) (collaborator principal))
```
Retrieves collaborator information including role and earnings.

**get-stream**
```clarity
(get-stream (stream-id uint))
```
Returns details of a specific streaming event.

**get-platform-stats**
```clarity
(get-platform-stats)
```
Returns global platform statistics including total streams and royalty pool.

**calculate-artist-share**
```clarity
(calculate-artist-share (track-id uint))
```
Calculates the artist's share of earnings for a specific track.

**get-track-revenue**
```clarity
(get-track-revenue (track-id uint))
```
Returns total revenue generated by a specific track.

## Data Structures

### Track
```clarity
{
  title: (string-ascii 128),
  artist: principal,
  ipfs-hash: (string-ascii 64),
  duration: uint,
  release-date: uint,
  total-streams: uint,
  total-earnings: uint,
  active: bool
}
```

### Collaborator
```clarity
{
  role: (string-ascii 32),
  royalty-split: uint,
  earnings: uint
}
```
Keyed by: `{track-id: uint, collaborator: principal}`

### Stream Record
```clarity
{
  track-id: uint,
  listener: principal,
  timestamp: uint,
  royalty-paid: uint
}
```

### Artist Statistics
```clarity
{
  total-tracks: uint,
  total-streams: uint,
  total-earned: uint
}
```

## Economic Model

### Streaming Royalties
- **Per-Stream Payment**: 1,000 base units
- **Distribution**: Automatically split among collaborators based on royalty percentages
- **Royalty Pool**: Accumulated platform-wide for analytics
- **Claim Mechanism**: Artists and collaborators can claim earnings at any time

### Revenue Flow
1. Listener streams track → 1,000 units paid
2. Royalty added to track's total earnings
3. Amount split according to collaborator percentages
4. Individual earnings updated in collaborator records
5. Artist statistics updated with new revenue

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Track or record does not exist |
| u102 | err-unauthorized | Caller not authorized for this action |
| u103 | err-invalid-split | Royalty split exceeds 100% |

## Usage Examples

### Registering a Track
```clarity
(contract-call? .music-royalty register-track 
  "Summer Vibes" 
  "QmXx9z8y7..." 
  u240 
  (list 
    {addr: 'SP2PRODUCER..., role: "Producer", split: u30}
    {addr: 'SP2FEATURED..., role: "Featured Artist", split: u20}
  ))
```

### Adding a Collaborator
```clarity
(contract-call? .music-royalty add-collaborator 
  u1 
  'SP2SONGWRITER... 
  "Songwriter" 
  u15)
```

### Streaming a Track
```clarity
(contract-call? .music-royalty stream-track u1)
```

### Updating Royalty Split
```clarity
(contract-call? .music-royalty update-royalty-split 
  u1 
  'SP2PRODUCER... 
  u35)
```

### Claiming Royalties
```clarity
(contract-call? .music-royalty claim-royalties u1)
```

### Checking Track Stats
```clarity
(contract-call? .music-royalty get-track u1)
(contract-call? .music-royalty get-track-revenue u1)
```

## Integration Guide

### IPFS Integration
The contract stores IPFS hashes for music files. Integration steps:
1. Upload audio file to IPFS
2. Obtain content hash (CID)
3. Store hash in contract during track registration
4. Frontend retrieves file using IPFS gateway

### Frontend Implementation
```javascript
// Example: Stream a track
async function streamTrack(trackId) {
  const result = await openContractCall({
    contractAddress: 'SP2...',
    contractName: 'music-royalty',
    functionName: 'stream-track',
    functionArgs: [uintCV(trackId)],
  });
  return result;
}

// Example: Get artist stats
async function getArtistStats(address) {
  const stats = await callReadOnlyFunction({
    contractAddress: 'SP2...',
    contractName: 'music-royalty',
    functionName: 'get-artist-stats',
    functionArgs: [principalCV(address)],
  });
  return stats;
}
```

## Security Features

- **Authorization Checks**: Only track artists can modify collaborators and settings
- **Input Validation**: Royalty splits cannot exceed 100%
- **Immutable Records**: Stream history cannot be altered or deleted
- **Active Status Control**: Artists can disable streaming if needed
- **Transparent Earnings**: All payments visible on-chain

## Platform Statistics

The contract tracks global metrics:
- Total streams across all tracks
- Cumulative royalty pool
- Per-artist aggregated statistics
- Individual track performance

## Business Logic

### Royalty Distribution Model
1. **Single Artist**: 100% of stream royalty
2. **With Collaborators**: Distributed based on defined splits
3. **Example Split**:
   - Artist: 50%
   - Producer: 30%
   - Featured Artist: 20%

### Collaborator Management
- Artists maintain full control over collaborator list
- Splits can be updated as agreements change
- Collaborators can be removed if necessary
- Each collaborator tracks their individual earnings

## Development & Testing

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testnet
- IPFS node or gateway access

### Local Testing
```bash
# Validate contract syntax
clarinet check

# Run test suite
clarinet test

# Interactive console
clarinet console
```

### Deployment
```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Roadmap

**Phase 1** (Current)
- Basic track registration and streaming
- Collaborator management
- Royalty tracking

**Phase 2** (Planned)
- Automated royalty distribution to collaborators
- NFT-based track ownership
- Playlist creation and curation
- Advanced analytics dashboard

**Phase 3** (Future)
- Token-gated exclusive content
- Fan patronage system
- Cross-platform integration
- DAO governance for platform decisions

## Use Cases

### Independent Artists
- Release music without intermediaries
- Maintain complete control over royalties
- Transparent earnings tracking
- Direct fan engagement

### Producers & Collaborators
- Guaranteed royalty payments
- Transparent split agreements
- Automated earnings tracking
- Verifiable contribution records

### Record Labels
- Multi-artist catalog management
- Transparent royalty accounting
- Reduced administrative overhead
- Immutable contract terms

## Best Practices

### For Artists
1. Verify IPFS hashes before registration
2. Clearly define collaborator roles
3. Set fair royalty splits before release
4. Regularly claim accumulated royalties
5. Monitor streaming statistics

### For Collaborators
1. Verify your royalty split percentage
2. Keep track of your wallet address
3. Claim royalties periodically
4. Maintain records of agreements

### For Platform Operators
1. Regular contract audits
2. Monitor for unusual activity
3. Maintain IPFS gateway availability
4. Provide clear documentation

## Technical Specifications

- **Blockchain**: Stacks (Bitcoin-secured)
- **Language**: Clarity
- **Storage**: IPFS for audio files, on-chain for metadata
- **Maximum Collaborators**: 10 per track
- **Title Length**: 128 characters
- **IPFS Hash Length**: 64 characters
- **Role Description**: 32 characters

## Limitations & Considerations

- Royalty distribution requires manual claim (no automatic transfers)
- Collaborator splits not validated to sum to 100% (trust-based)
- No dispute resolution mechanism built-in
- IPFS availability depends on pinning services
- Stream counting relies on honest frontend integration

## FAQ

**Q: How are royalties calculated?**
A: Each stream generates 1,000 base units. This amount is split among the artist and all collaborators based on their defined percentages.

**Q: Can I remove a collaborator after tracks are released?**
A: Yes, but their historical earnings remain recorded. This should be done carefully and with legal agreements in place.

**Q: What happens to unclaimed royalties?**
A: Royalties remain in the contract and can be claimed at any time. There is no expiration.

**Q: Can I change royalty splits after release?**
A: Yes, the track artist can update collaborator splits at any time using `update-royalty-split`.

**Q: How do I ensure my music files remain available?**
A: Use a reliable IPFS pinning service like Pinata or Filebase to ensure files remain accessible.

## Contributing

Contributions welcome! Areas for improvement:
- Automated royalty distribution
- Enhanced validation logic
- Additional artist features
- Improved statistics tracking

## License

MIT License - Open source and free to use

## Support & Resources

- **Documentation**: This README
- **Smart Contract**: View on Stacks Explorer
- **Community**: Join discussions on GitHub
- **Bug Reports**: Submit via GitHub Issues

---

**Disclaimer**: This smart contract handles royalty tracking but does not provide legal agreements or copyright registration. Artists should maintain proper legal documentation for all collaborations and rights management.
