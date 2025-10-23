# 🚜 AgriChain Cooperative (ACC)

A decentralized agricultural cooperative platform built on blockchain technology. Connect farmers, share resources, pool funds, and build sustainable agricultural communities through transparent governance and mutual support.

## 🌾 Features

- **👨‍🌾 Farmer Registration**: Join the cooperative with membership fees
- **🚜 Resource Sharing**: List and book agricultural equipment and resources
- **💰 Cooperative Fund**: Pool resources for community projects
- **🗳️ Democratic Governance**: Vote on funding proposals
- **🌽 Harvest Trading**: Record and trade harvests within the community
- **📊 Reputation System**: Build trust through active participation
- **📈 Transparent Analytics**: Track cooperative performance and growth
- **🏛️ Decentralized Management**: Community-owned and operated

## 🌱 How It Works

### Cooperative Membership
1. **🔐 Registration**: Pay membership fee to join the cooperative
2. **📋 Profile Setup**: Create farmer profile with farm details
3. **🏆 Reputation Building**: Earn reputation through contributions
4. **🤝 Community Participation**: Engage in cooperative activities

### Resource Economy
- **Equipment Sharing**: List tractors, tools, and machinery
- **Booking System**: Reserve resources with transparent pricing
- **Fair Distribution**: 2% platform fee supports cooperative fund
- **Usage Tracking**: Monitor resource utilization and efficiency

### Governance & Funding
- **Proposal Creation**: Submit funding requests for projects
- **Democratic Voting**: All active members vote on proposals
- **Fund Distribution**: Approved proposals receive cooperative funds
- **Transparent Process**: All votes and decisions recorded on-chain

## 🔧 Contract Functions

### Farmer Management

#### `register-farmer`
Join the agricultural cooperative.
```clarity
(register-farmer name farm-size crop-type location)
```
- **name**: Farmer's name (max 256 chars)
- **farm-size**: Farm size in acres
- **crop-type**: Primary crop grown (max 64 chars)
- **location**: Farm location (max 128 chars)
- **membership-fee**: 10,000 µSTX required

### Resource Sharing

#### `add-resource`
List agricultural equipment or resources.
```clarity
(add-resource resource-type description cost-per-use location)
```
- **resource-type**: Type of resource (max 64 chars)
- **description**: Resource details (max 256 chars)
- **cost-per-use**: Rental cost per usage period
- **location**: Resource location

#### `book-resource`
Reserve a resource for specified duration.
```clarity
(book-resource resource-id duration)
```
- **resource-id**: ID of resource to book
- **duration**: Booking duration in blocks
- Platform fee: 2% goes to cooperative fund

### Governance System

#### `create-proposal`
Submit a funding proposal to the cooperative.
```clarity
(create-proposal title description amount-requested)
```
- **title**: Proposal title (max 256 chars)
- **description**: Detailed proposal (max 512 chars)
- **amount-requested**: Funding amount (min 50,000 µSTX)

#### `vote-on-proposal`
Vote on active proposals (members only).
```clarity
(vote-on-proposal proposal-id vote-for)
```
- **proposal-id**: Proposal to vote on
- **vote-for**: true for yes, false for no
- Voting period: 1000 blocks

#### `execute-proposal`
Execute approved proposals after voting ends.
```clarity
(execute-proposal proposal-id)
```

### Harvest & Trading

#### `record-harvest`
Record crop harvest for trading.
```clarity
(record-harvest crop-type quantity quality-grade price-per-unit)
```
- **crop-type**: Type of crop harvested
- **quantity**: Amount harvested
- **quality-grade**: Quality rating (1-5 scale)
- **price-per-unit**: Price per unit in µSTX

#### `buy-harvest`
Purchase harvest from other farmers.
```clarity
(buy-harvest harvest-id)
```

### Community Functions

#### `contribute-to-fund`
Make additional contributions to cooperative fund.
```clarity
(contribute-to-fund amount)
```
- Increases reputation score
- Supports community projects

### Query Functions

#### `get-farmer`
Retrieve farmer profile and statistics.

#### `get-cooperative-stats`
Get comprehensive cooperative metrics.

#### `get-available-resources`
List all available resources for booking.

## 🛠️ Usage Examples

### Register as a Farmer
```bash
clarinet console
(contract-call? .agri-coop register-farmer 
  "John Smith" 
  u150 
  "Corn" 
  "Iowa, USA")
```

### List Farm Equipment
```bash
(contract-call? .agri-coop add-resource 
  "Tractor" 
  "John Deere 5075E - 75hp utility tractor" 
  u5000 
  "Farm District 5")
```

### Book Resource
```bash
;; Book tractor for 48 blocks (48 hours)
(contract-call? .agri-coop book-resource u1 u48)
```

### Create Funding Proposal
```bash
(contract-call? .agri-coop create-proposal 
  "Community Storage Facility" 
  "Build shared grain storage facility for 50 farmers" 
  u500000)
```

### Vote on Proposal
```bash
(contract-call? .agri-coop vote-on-proposal u1 true)
```

### Record Harvest
```bash
(contract-call? .agri-coop record-harvest 
  "Wheat" 
  u10000 
  u4 
  u50)
```

### Check Cooperative Stats
```bash
(contract-call? .agri-coop get-cooperative-stats)
```

## 🔧 Development Setup

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- Node.js (for testing)

### Installation
```bash
git clone <repository>
cd Agri-Chain-Cooperative
clarinet check
```

### Testing
```bash
npm install
npm test
```

## 📖 Contract Details

- **Contract Name**: `agri-coop`
- **Network**: Stacks Blockchain
- **Language**: Clarity
- **Lines of Code**: 474
- **Membership Fee**: 10,000 µSTX
- **Min Proposal Amount**: 50,000 µSTX
- **Voting Period**: 1000 blocks (~7 days)
- **Resource Fee**: 2% (20/1000)

## 🛡️ Security Features

- ✅ Membership verification for all functions
- ✅ One-time registration per farmer
- ✅ Proposal amount validation
- ✅ Voting period enforcement
- ✅ One vote per member per proposal
- ✅ Resource availability checks
- ✅ Harvest quality validation (1-5 scale)
- ✅ Admin controls for member management

## 💰 Economics & Governance

### Cooperative Fund Sources
1. **Membership Fees**: 10,000 µSTX per farmer
2. **Resource Fees**: 2% from all resource bookings
3. **Voluntary Contributions**: Additional member donations
4. **Platform Growth**: Expanding membership base

### Democratic Governance
- **Proposal System**: Any member can submit funding requests
- **Voting Rights**: All active members can vote
- **Majority Rule**: Proposals pass with more yes than no votes
- **Transparent Process**: All votes recorded on blockchain

### Reputation System
- **Base Score**: 100 points for new members
- **Contribution Bonus**: Points for fund contributions
- **Activity Tracking**: Participation in governance and resource sharing

## 🚜 Agricultural Use Cases

### Equipment Sharing
- **Tractors & Machinery**: Heavy equipment sharing
- **Specialized Tools**: Access to expensive farming tools
- **Seasonal Resources**: Equipment needed for specific seasons
- **Cost Reduction**: Shared ownership reduces individual costs

### Community Projects
- **Storage Facilities**: Shared grain and produce storage
- **Processing Equipment**: Community-owned processing facilities
- **Infrastructure**: Irrigation systems and farm roads
- **Knowledge Sharing**: Training and education programs

### Market Access
- **Collective Bargaining**: Better prices through group negotiations
- **Direct Sales**: Farmer-to-farmer trading within cooperative
- **Quality Assurance**: Community-verified product quality
- **Supply Chain**: Coordinated harvesting and distribution

## 📊 Platform Analytics

Track key cooperative metrics:
- Total registered farmers and geographic distribution
- Resource utilization rates and booking patterns
- Proposal success rates and funding distribution
- Harvest volumes and trading activity
- Member reputation scores and participation levels
- Cooperative fund growth and allocation

## 🌍 Impact & Sustainability

### Economic Benefits
- **Cost Savings**: Shared resources reduce individual expenses
- **Income Generation**: Additional revenue through resource sharing
- **Market Access**: Better prices through collective action
- **Risk Mitigation**: Diversified income sources

### Social Impact
- **Community Building**: Stronger farmer relationships
- **Knowledge Transfer**: Shared expertise and best practices
- **Democratic Participation**: Inclusive decision-making process
- **Rural Development**: Strengthened rural economies

### Environmental Benefits
- **Resource Efficiency**: Optimized equipment utilization
- **Sustainable Practices**: Community-supported sustainability initiatives
- **Reduced Waste**: Better coordination reduces excess production
- **Conservation Projects**: Funding for environmental initiatives

## 🚀 Future Enhancements

- **🌐 Multi-language Support**: Serve diverse farming communities
- **📱 Mobile Integration**: Smartphone apps for farmers
- **🔗 Supply Chain Integration**: Connect with buyers and markets
- **📊 Analytics Dashboard**: Advanced reporting and insights
- **🤖 Smart Contracts**: Automated resource scheduling
- **💡 IoT Integration**: Connect farming sensors and equipment

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests: `clarinet check`
5. Submit a pull request

## 📄 License

This project is open source. See LICENSE file for details.

## 🆘 Support

For questions or issues:
- Create an issue on GitHub
- Join our community discussions
- Check the documentation

---

*Empowering farmers through blockchain-based cooperation* 🌾🤝
