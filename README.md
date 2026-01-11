A privacy-focused epidemic tracking system built on the Stacks blockchain using Clarity smart contracts. VirusNet enables transparent, immutable, and privacy-preserving tracking of disease outbreaks while maintaining patient confidentiality through cryptographic hashing.

## 🚀 Overview

VirusNet provides a decentralized platform for health authorities to:
- Track disease outbreaks across multiple locations
- Report and manage epidemic cases with privacy protection
- Monitor outbreak status and alert levels
- Aggregate statistics while preserving individual privacy
- Coordinate emergency responses through blockchain-based alerts

## 🔐 Privacy Features

- **Anonymized Reporting**: Patient data is hashed using cryptographic functions
- **Age Group Categorization**: Instead of exact ages, uses broad age groups (0-18, 19-35, 36-55, 56-75, 75+)
- **Symptom Hashing**: Symptoms are stored as secure hashes, not plaintext
- **Reporter Privacy**: Health authority IDs are hashed for additional privacy protection

## 📊 Core Features

### Outbreak Management
- Register new disease outbreaks with location and severity data
- Update outbreak status (Active, Contained, Resolved, Monitoring)
- Set and modify alert levels (Low, Medium, High, Critical)
- Track case counts, recoveries, and fatalities

### Location Registry
- Register geographical locations with population data
- Track risk levels and active outbreak counts
- Maintain location-specific statistics
- Monitor regional epidemic trends

### Case Reporting
- Privacy-focused case reporting with anonymization
- Age group and severity tracking
- Outcome management (recovery/fatality updates)
- Real-time statistics aggregation

### Authorization System
- Multi-level authorization for health authorities
- Contract owner controls for critical functions
- Reporter verification and management
- Emergency alert capabilities

## 🛠️ Technical Architecture

### Smart Contract Structure
```clarity
epidemic-tracker.clar (487+ lines)
├── Constants & Error Definitions
├── Data Variables (counters)
├── Maps (core data structures)
│   ├── outbreaks - Disease outbreak tracking
│   ├── locations - Geographic location registry
│   ├── case-reports - Anonymized patient data
│   ├── authorized-reporters - Health authority management
│   ├── location-stats - Aggregated statistics
│   └── disease-info - Disease information database
├── Read-Only Functions (data queries)
└── Public Functions (state mutations)
```

### Data Models

#### Outbreak Record
```clarity
{
  outbreak-id: uint,
  disease-name: string-ascii(64),
  location-id: uint,
  status: uint, // 1=Active, 2=Contained, 3=Resolved, 4=Monitoring
  alert-level: uint, // 1=Low, 2=Medium, 3=High, 4=Critical
  reported-by: principal,
  created-at: uint,
  updated-at: uint,
  case-count: uint,
  recovery-count: uint,
  fatality-count: uint,
  description: string-ascii(256)
}
```

#### Case Report (Privacy-Focused)
```clarity
{
  report-id: uint,
  outbreak-id: uint,
  location-id: uint,
  age-group: uint, // 1=0-18, 2=19-35, 3=36-55, 4=56-75, 5=75+
  symptoms-hash: buff(32), // Cryptographic hash of symptoms
  severity: uint, // 1-5 scale
  outcome: uint, // 1=recovered, 2=active, 3=deceased
  reported-at: uint,
  reporter-hash: buff(32) // Hashed reporter identifier
}
```

## 🔧 Usage

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for deployment

### Setup
```bash
# Clone and setup
git clone <repository>
cd VirusNet
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Core Functions

#### For Contract Owner
```clarity
;; Register a new location
(contract-call? .epidemic-tracker register-location "New York City" "NY" u8400000)

;; Authorize a health reporter
(contract-call? .epidemic-tracker authorize-reporter 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 "Dr. Smith" "NYC Health Dept")

;; Register disease information
(contract-call? .epidemic-tracker register-disease "COVID-19" "Respiratory" u1 u5 u14 u200)
```

#### For Authorized Reporters
```clarity
;; Report a new outbreak
(contract-call? .epidemic-tracker report-outbreak "COVID-19" u1 u3 "Community transmission detected")

;; Report a case with privacy protection
(contract-call? .epidemic-tracker report-case u1 u1 u3 0x1234...hash u4 0x5678...reporter-hash)

;; Update case outcome
(contract-call? .epidemic-tracker update-case-outcome u1 u1) ;; Mark as recovered
```

#### Query Functions
```clarity
;; Get outbreak information
(contract-call? .epidemic-tracker get-outbreak u1)

;; Get location statistics
(contract-call? .epidemic-tracker get-location-stats u1)

;; Check if address is authorized
(contract-call? .epidemic-tracker is-authorized-reporter 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## 🔍 Status Codes

### Outbreak Status
- `1` - Active: Ongoing outbreak
- `2` - Contained: Under control but monitoring continues
- `3` - Resolved: Outbreak ended
- `4` - Monitoring: Surveillance phase

### Alert Levels
- `1` - Low: Minimal risk
- `2` - Medium: Moderate concern
- `3` - High: Significant threat
- `4` - Critical: Emergency response required

### Case Outcomes
- `1` - Recovered: Patient has recovered
- `2` - Active: Case is ongoing
- `3` - Deceased: Fatal outcome

## 🧪 Testing

The project includes comprehensive TypeScript tests using the Clarinet JS SDK:

```bash
# Run all tests
npm test

# Check contract compilation
clarinet check
```

## 🌐 Deployment

### Testnet Deployment
```bash
clarinet publish --testnet
```

### Mainnet Deployment
```bash
clarinet publish --mainnet
```

## 📈 Statistics & Analytics

The system automatically maintains:
- Total cases per location
- Active vs resolved cases
- Recovery and mortality rates
- Outbreak timeline tracking
- Regional risk assessment
- Disease transmission patterns

## 🔒 Security Considerations

- **Authorization**: Only contract owner can register locations and authorize reporters
- **Data Validation**: Comprehensive input validation on all functions
- **Privacy**: Personal identifiable information is never stored in plaintext
- **Immutability**: All records are permanently stored on blockchain
- **Transparency**: Public access to anonymized epidemic data

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make changes and add tests
4. Run `clarinet check` to validate
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - promoting open healthcare innovation while maintaining privacy standards.

## 🆘 Emergency Protocols

The contract includes emergency alert functionality:
- Only contract owner can trigger emergency alerts
- Automatically escalates outbreak to critical level
- Immutable emergency message storage
- Real-time notification capability

## 📞 Support

For technical support or health authority onboarding:
- Create GitHub issues for bugs
- Contact development team for integration support
- Review documentation for implementation guidance

---

**VirusNet: Protecting Public Health Through Blockchain Innovation** 🩺🔗