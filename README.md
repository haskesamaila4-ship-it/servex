
[![Clarity](https://img.shields.io/badge/Clarity-Smart%20Contract-blue)](https://clarity-lang.org/)
[![Stacks](https://img.shields.io/badge/Stacks-Blockchain-orange)](https://www.stacks.co/)

## Overview

**ServeX** is a comprehensive blockchain-based system for tracking, verifying, and credentialing volunteer service. Built on the Stacks blockchain using Clarity smart contracts, ServeX provides a transparent and immutable record of volunteer contributions while enabling organizations to verify and rate volunteer services.

## 🎯 Key Features

### For Volunteers
- **Digital Profile Creation**: Register with skills, contact information, and credentials
- **Service Logging**: Record volunteer hours and activities with detailed descriptions
- **Skill Certification**: Get certified by verified organizations for specific skills
- **Reputation Building**: Earn reputation points and maintain rating averages
- **Immutable Records**: All volunteer history stored permanently on blockchain

### For Organizations
- **Organization Registration**: Create verified organization profiles
- **Service Verification**: Verify and rate volunteer services (1-5 stars)
- **Skill Certification**: Certify volunteers in specific skill areas
- **Volunteer Management**: Track volunteers and total hours recorded
- **Admin Controls**: Manage organization-specific verification processes

### For System Administrators
- **Organization Verification**: Verify legitimate organizations
- **Volunteer Verification**: Verify volunteer profiles
- **System Controls**: Emergency pause/resume contract functionality
- **Global Statistics**: Track total volunteer hours and system usage

## 🏗️ Architecture

### Smart Contract Structure

```
volunteer-credentials.clar (455 lines)
├── Constants & Error Handling
├── Data Variables (counters, stats)
├── Data Maps
│   ├── organizations
│   ├── volunteers  
│   ├── service-records
│   ├── volunteer-wallet-to-id
│   ├── organization-admins
│   └── skill-certifications
├── Private Functions (utilities)
├── Read-Only Functions (queries)
└── Public Functions (state changes)
```

### Core Data Models

#### Volunteer Profile
- Wallet address, name, email
- Skills list (up to 10)
- Total hours, services, average rating
- Registration date, verification status
- Reputation points

#### Organization Profile
- Name, description, contact info
- Verification status and date
- Admin wallet, volunteer count
- Total hours recorded, reputation score

#### Service Record
- Volunteer and organization IDs
- Service type, description
- Hours completed, date range
- Verification status, rating
- Skills used, verifier info

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) CLI installed
- Node.js and npm for testing
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd servex

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Project Structure

```
servex/
├── contracts/
│   └── volunteer-credentials.clar    # Main smart contract
├── tests/
│   └── volunteer-credentials.test.ts # TypeScript tests
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml                     # Project configuration
├── package.json                      # Node.js dependencies
└── README.md                         # This file
```

## 📝 Usage Examples

### Register as a Volunteer

```clarity
(contract-call? .volunteer-credentials register-volunteer
  "Alice Johnson"
  "alice@email.com" 
  (list "Teaching" "Mentoring" "Event Planning"))
```

### Register an Organization

```clarity
(contract-call? .volunteer-credentials register-organization
  "Local Food Bank"
  "Providing meals to families in need"
  "contact@foodbank.org")
```

### Log Volunteer Service

```clarity
(contract-call? .volunteer-credentials log-volunteer-service
  u1                    ;; volunteer-id
  u1                    ;; organization-id
  "Food Distribution"   ;; service-type
  "Helped distribute meals to 50 families"
  u8                    ;; hours-completed
  u1000                 ;; start-date (block height)
  u1008                 ;; end-date (block height)
  (list "Organization" "Customer Service"))
```

### Verify Service (Organization Admin)

```clarity
(contract-call? .volunteer-credentials verify-service
  u1                    ;; service-id
  u5)                   ;; rating (1-5 stars)
```

## 🔒 Security Features

### Access Control
- **Contract Owner**: Can verify organizations and volunteers, toggle contract status
- **Organization Admins**: Can verify services and certify skills for their organization
- **Volunteers**: Can register and log services
- **Public**: Can read all data (transparency)

### Input Validation
- Hours validation (1-1000 per service)
- Rating validation (1-5 stars)
- Date validation (start ≤ end date)
- Duplicate registration prevention
- Empty/invalid data checks

### Error Handling
- 11 distinct error codes for different failure scenarios
- Comprehensive error messages
- Proper state validation before operations

## 📊 System Statistics

The contract tracks:
- Total registered volunteers
- Total verified organizations
- Total service records
- Total volunteer hours across all services
- Contract active status

Query with: `(contract-call? .volunteer-credentials get-contract-stats)`

## 🧪 Testing

Run the test suite:

```bash
# Install dependencies
npm install

# Run all tests
npm test

# Run with coverage
npm run test:coverage
```

## 🌐 Network Configuration

### Devnet (Local Development)
- Fast iterations and testing
- No real STX required

### Testnet
- Public testing environment
- Get test STX from faucet

### Mainnet
- Production deployment
- Real STX required

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Run tests (`clarinet check && npm test`)
4. Commit changes (`git commit -m 'Add amazing feature'`)
5. Push to branch (`git push origin feature/amazing-feature`)
6. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🛟 Support

- **Documentation**: [Clarity Language Guide](https://clarity-lang.org/)
- **Stacks**: [Official Documentation](https://docs.stacks.co/)
- **Clarinet**: [Developer Tools](https://github.com/hirosystems/clarinet)

## 🗺️ Roadmap

### Phase 1 (Current)
- ✅ Basic volunteer registration and service logging
- ✅ Organization verification system
- ✅ Service verification and rating
- ✅ Skill certification system

### Phase 2 (Future)
- 🔄 Advanced search and filtering
- 🔄 Batch operations for efficiency  
- 🔄 Integration with external identity providers
- 🔄 Mobile app interface

### Phase 3 (Future)
- 🔄 NFT credentials for achievements
- 🔄 Cross-chain compatibility
- 🔄 Governance token for platform decisions
- 🔄 Advanced analytics and reporting

---

**Built with ❤️ for the volunteer community on Stacks blockchain**