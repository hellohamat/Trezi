# Trezi - Secure Digital Treasury Smart Contract

![Stacks](https://img.shields.io/badge/Stacks-Blockchain-5546FF)
![Clarity](https://img.shields.io/badge/Language-Clarity-blue)
![License](https://img.shields.io/badge/License-MIT-green)

## Overview

**Trezi** is a secure, decentralized treasury management system built on the Stacks blockchain using Clarity smart contracts. It enables users to create personal digital treasuries for storing, managing, and tracking their STX tokens with full transparency and security.

## Features

### Core Functionality
- **Personal Treasuries**: Create and manage individual treasury accounts
- **Secure Deposits**: Safely deposit STX tokens into your treasury
- **Controlled Withdrawals**: Withdraw funds with balance validation
- **Metadata Management**: Customize treasury names and descriptions
- **Activity Tracking**: Monitor all treasury activities with timestamps

### Security Features
- ✅ Owner-based access control
- ✅ Comprehensive error handling
- ✅ Balance validation before withdrawals
- ✅ Emergency pause mechanism
- ✅ Duplicate treasury prevention
- ✅ Transfer failure protection

### Analytics & Tracking
- Real-time balance monitoring
- Total deposits and withdrawals tracking
- Treasury creation timestamps
- Last activity tracking
- Global statistics (total treasuries, total deposited)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli) - Command line interface for Stacks
- Node.js >= 14.x (for testing scripts)

### Setup

1. **Clone the repository**
```bash
git clone https://github.com/yourusername/trezi-contract.git
cd trezi-contract
```

2. **Initialize Clarinet project**
```bash
clarinet new trezi
cd trezi
```

3. **Add the contract**
Copy the Trezi contract code into `contracts/trezi.clar`

4. **Configure Clarinet.toml**
```toml
[project]
name = "trezi"
requirements = []
[contracts.trezi]
path = "contracts/trezi.clar"
```

## Contract Deployment

### Testnet Deployment

1. **Check the contract**
```bash
clarinet check
```

2. **Test the contract**
```bash
clarinet test
```

3. **Deploy to testnet**
```bash
stx deploy_contract trezi.clar trezi \
  --testnet \
  -k your_private_key
```

### Mainnet Deployment

```bash
stx deploy_contract trezi.clar trezi \
  --mainnet \
  -k your_private_key
```

**⚠️ Warning**: Always test thoroughly on testnet before mainnet deployment!

## Function Reference

### Public Functions

#### `create-treasury`
Creates a new treasury for the caller.

**Parameters:**
- `name` (string-ascii 50): Treasury name
- `description` (string-ascii 200): Treasury description

**Returns:** `(response bool uint)`

**Example:**
```clarity
(contract-call? .trezi create-treasury "My Savings" "Personal savings treasury")
```

---

#### `deposit`
Deposits STX tokens into the caller's treasury.

**Parameters:**
- `amount` (uint): Amount of STX to deposit (in microSTX)

**Returns:** `(response uint uint)`

**Example:**
```clarity
(contract-call? .trezi deposit u1000000) ;; Deposit 1 STX
```

---

#### `withdraw`
Withdraws STX tokens from the caller's treasury.

**Parameters:**
- `amount` (uint): Amount of STX to withdraw (in microSTX)

**Returns:** `(response uint uint)`

**Example:**
```clarity
(contract-call? .trezi withdraw u500000) ;; Withdraw 0.5 STX
```

---

#### `update-treasury-metadata`
Updates the name and description of the caller's treasury.

**Parameters:**
- `name` (string-ascii 50): New treasury name
- `description` (string-ascii 200): New treasury description

**Returns:** `(response bool uint)`

**Example:**
```clarity
(contract-call? .trezi update-treasury-metadata "Emergency Fund" "Updated description")
```

---

### Read-Only Functions

#### `get-treasury`
Retrieves complete treasury information for a user.

**Parameters:**
- `user` (principal): User's principal address

**Returns:** `(optional treasury-data)`

**Example:**
```clarity
(contract-call? .trezi get-treasury 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

---

#### `get-treasury-balance`
Gets the current balance of a treasury.

**Parameters:**
- `user` (principal): User's principal address

**Returns:** `(response uint uint)`

**Example:**
```clarity
(contract-call? .trezi get-treasury-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

---

#### `get-treasury-metadata`
Retrieves treasury metadata (name and description).

**Parameters:**
- `user` (principal): User's principal address

**Returns:** `(optional metadata)`

---

#### `get-total-treasuries`
Returns the total number of treasuries created.

**Returns:** `(response uint uint)`

---

#### `get-total-deposited`
Returns the total amount of STX deposited across all treasuries.

**Returns:** `(response uint uint)`

---

#### `is-contract-paused`
Checks if the contract is currently paused.

**Returns:** `(response bool uint)`

---

#### `get-contract-owner`
Returns the contract owner's principal.

**Returns:** `(response principal uint)`

---

### Admin Functions

#### `toggle-pause`
Pauses or unpauses the contract (owner only).

**Returns:** `(response bool uint)`

**Example:**
```clarity
(contract-call? .trezi toggle-pause)
```

---

#### `emergency-withdraw`
Emergency withdrawal function for contract owner.

**Parameters:**
- `amount` (uint): Amount to withdraw
- `recipient` (principal): Recipient address

**Returns:** `(response uint uint)`

## Usage Examples

### Creating and Using a Treasury

```clarity
;; 1. Create a new treasury
(contract-call? .trezi create-treasury 
  "College Fund" 
  "Saving for my child's education")

;; 2. Deposit 10 STX
(contract-call? .trezi deposit u10000000)

;; 3. Check balance
(contract-call? .trezi get-treasury-balance tx-sender)

;; 4. Withdraw 2 STX
(contract-call? .trezi withdraw u2000000)

;; 5. Update metadata
(contract-call? .trezi update-treasury-metadata 
  "College & Emergency Fund" 
  "Combined savings for education and emergencies")

;; 6. View complete treasury details
(contract-call? .trezi get-treasury tx-sender)
```

### JavaScript Integration (using @stacks/transactions)

```javascript
import { 
  makeContractCall, 
  broadcastTransaction,
  AnchorMode,
  PostConditionMode,
  standardPrincipalCV,
  uintCV,
  stringAsciiCV
} from '@stacks/transactions';
import { StacksTestnet } from '@stacks/network';

// Create Treasury
async function createTreasury(name, description, privateKey) {
  const network = new StacksTestnet();
  
  const txOptions = {
    contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
    contractName: 'trezi',
    functionName: 'create-treasury',
    functionArgs: [
      stringAsciiCV(name),
      stringAsciiCV(description)
    ],
    senderKey: privateKey,
    network,
    anchorMode: AnchorMode.Any,
    postConditionMode: PostConditionMode.Allow,
  };
  
  const transaction = await makeContractCall(txOptions);
  const result = await broadcastTransaction(transaction, network);
  return result;
}

// Deposit STX
async function deposit(amount, privateKey) {
  const network = new StacksTestnet();
  
  const txOptions = {
    contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
    contractName: 'trezi',
    functionName: 'deposit',
    functionArgs: [uintCV(amount)],
    senderKey: privateKey,
    network,
    anchorMode: AnchorMode.Any,
  };
  
  const transaction = await makeContractCall(txOptions);
  const result = await broadcastTransaction(transaction, network);
  return result;
}

// Get Balance
async function getBalance(userAddress) {
  const network = new StacksTestnet();
  
  const txOptions = {
    contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
    contractName: 'trezi',
    functionName: 'get-treasury-balance',
    functionArgs: [standardPrincipalCV(userAddress)],
    network,
  };
  
  // This is a read-only call
  const result = await callReadOnlyFunction(txOptions);
  return result;
}
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Function can only be called by contract owner |
| u101 | `err-insufficient-balance` | Insufficient balance for withdrawal |
| u102 | `err-invalid-amount` | Invalid amount (must be greater than 0) |
| u103 | `err-treasury-not-found` | Treasury does not exist for this user |
| u104 | `err-transfer-failed` | STX transfer operation failed |
| u105 | `err-already-exists` | Treasury already exists for this user |
| u106 | `err-unauthorized` | Unauthorized operation (contract may be paused) |

### Error Handling Example

```clarity
(match (contract-call? .trezi withdraw u1000000)
  success (begin
    (print "Withdrawal successful")
    success)
  error (begin
    (print "Withdrawal failed")
    (if (is-eq error u101)
      (print "Insufficient balance")
      (if (is-eq error u102)
        (print "Invalid amount")
        (print "Unknown error")))
    error))
```

## Security Considerations

### Best Practices

1. **Amount Validation**: Always validate amounts before calling deposit/withdraw functions
2. **Balance Checks**: Check balance before attempting withdrawals
3. **Treasury Existence**: Verify treasury exists before operations
4. **Private Key Security**: Never expose private keys in code or repositories
5. **Testing**: Thoroughly test on testnet before mainnet deployment

### Known Limitations

- Each principal can only have ONE treasury
- Minimum transaction amount: 1 microSTX (u1)
- String limits: Name (50 chars), Description (200 chars)
- Contract can be paused by owner, blocking all user operations

### Audit Recommendations

Before production use, consider:
- Independent security audit
- Formal verification of critical functions
- Stress testing with high transaction volumes
- Edge case testing (overflow, underflow scenarios)

## Testing

### Unit Tests with Clarinet

Create a test file `tests/trezi_test.ts`:

```typescript
import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.0.0/index.ts';
import { assertEquals } from 'https://deno.land/std@0.90.0/testing/asserts.ts';

Clarinet.test({
  name: "Test treasury creation",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const deployer = accounts.get('deployer')!;
    const wallet1 = accounts.get('wallet_1')!;
    
    let block = chain.mineBlock([
      Tx.contractCall('trezi', 'create-treasury', 
        [types.ascii("My Treasury"), types.ascii("Test description")], 
        wallet1.address)
    ]);
    
    block.receipts[0].result.expectOk().expectBool(true);
  }
});

Clarinet.test({
  name: "Test deposit and withdrawal",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const wallet1 = accounts.get('wallet_1')!;
    
    let block = chain.mineBlock([
      Tx.contractCall('trezi', 'create-treasury', 
        [types.ascii("Test"), types.ascii("Test")], 
        wallet1.address),
      Tx.contractCall('trezi', 'deposit', 
        [types.uint(1000000)], 
        wallet1.address),
      Tx.contractCall('trezi', 'get-treasury-balance', 
        [types.principal(wallet1.address)], 
        wallet1.address),
    ]);
    
    block.receipts[1].result.expectOk().expectUint(1000000);
  }
});
```

Run tests:
```bash
clarinet test
```

## Architecture

### Data Structures

```clarity
;; Treasury Data
{
  balance: uint,              // Current STX balance
  total-deposited: uint,      // Lifetime deposits
  total-withdrawn: uint,      // Lifetime withdrawals
  created-at: uint,          // Block height of creation
  last-activity: uint        // Block height of last activity
}

;; Metadata
{
  name: (string-ascii 50),
  description: (string-ascii 200)
}
```

### State Management

- **Data Variables**: Contract-level state (total treasuries, total deposited, pause status)
- **Data Maps**: User-specific data (treasury details, metadata)
- **Principal-based**: Each treasury is mapped to a unique principal address

## Roadmap

### Version 1.0 (Current)
- ✅ Basic treasury creation
- ✅ Deposit/withdrawal functionality
- ✅ Metadata management
- ✅ Admin controls

### Version 2.0 (Planned)
- [ ] Multi-signature support
- [ ] Scheduled deposits/withdrawals
- [ ] Treasury sharing/delegation
- [ ] Interest accrual mechanism
- [ ] Treasury transfer functionality

### Version 3.0 (Future)
- [ ] Integration with DeFi protocols
- [ ] Automated savings strategies
- [ ] Treasury analytics dashboard
- [ ] Mobile app integration

## Contributing

We welcome contributions! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines

- Follow Clarity best practices
- Write comprehensive tests
- Update documentation
- Maintain backward compatibility
- Add clear commit messages

## Support

- **Documentation**: [Full docs](https://docs.trezi.io)
- **Discord**: [Join our community](https://discord.gg/trezi)
- **Twitter**: [@TreziProtocol](https://twitter.com/treziprotocol)
- **Issues**: [GitHub Issues](https://github.com/yourusername/trezi-contract/issues)