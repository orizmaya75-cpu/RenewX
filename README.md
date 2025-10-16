
## Overview

RenewX is a blockchain-based marketplace for trading renewable energy credits (RECs). The platform enables renewable energy producers to tokenize their clean power generation and trade these credits with buyers seeking to offset their carbon footprint or meet renewable energy requirements.

## Key Features

- **Tokenized Renewable Credits**: Convert renewable energy production into tradeable digital tokens
- **Transparent Marketplace**: Open trading platform with real-time pricing and transaction history
- **Energy Source Verification**: Certified tracking of energy source types and production methods
- **Automated Compliance**: Built-in verification for regulatory compliance and standards
- **Carbon Offset Tracking**: Complete audit trail for environmental impact calculations
- **Producer Registration**: Verified renewable energy producer onboarding and management

## System Architecture

The RenewX system consists of two main smart contracts:

### 1. Credit Token Contract (`credit-token.clar`)
- Manages the creation and lifecycle of renewable energy credit tokens
- Handles producer registration and verification processes
- Controls token minting based on verified renewable energy production
- Provides metadata storage for energy source details and certifications
- Manages token transfers and balance tracking
- Implements compliance checks and regulatory requirements

### 2. Marketplace Contract (`marketplace.clar`)
- Facilitates peer-to-peer trading of renewable energy credits
- Manages buy and sell order creation and matching
- Handles price discovery and transaction settlement
- Provides trading history and market analytics
- Implements escrow functionality for secure transactions
- Manages trading fees and revenue distribution

## How It Works

### For Renewable Energy Producers
1. **Registration**: Apply for verified producer status with documentation of renewable energy facilities
2. **Production Verification**: Submit energy production data with third-party verification
3. **Credit Minting**: Receive REC tokens based on verified clean energy production
4. **Market Participation**: List credits for sale on the marketplace at desired prices
5. **Revenue Generation**: Earn additional income by selling environmental attributes of clean energy

### For Credit Buyers
1. **Market Discovery**: Browse available renewable energy credits by source, location, and price
2. **Purchase Transactions**: Buy credits directly from producers or through market orders
3. **Offset Verification**: Receive verifiable proof of renewable energy credit ownership
4. **Compliance Reporting**: Use credits to meet regulatory requirements or sustainability goals
5. **Portfolio Management**: Track credit holdings and environmental impact over time

## Energy Source Types

The system supports various renewable energy sources:

- **Solar Power**: Photovoltaic and concentrated solar power installations
- **Wind Energy**: Onshore and offshore wind turbine installations
- **Hydroelectric**: Small and large-scale hydroelectric power generation
- **Geothermal**: Ground-source heat and geothermal power plants
- **Biomass**: Sustainable biomass and biogas energy production
- **Ocean Energy**: Tidal and wave power generation systems

## Credit Properties

Each renewable energy credit token contains:
- **Energy Amount**: Quantity of renewable energy represented (MWh)
- **Source Type**: Category of renewable energy source
- **Production Date**: Timestamp of energy generation period
- **Location Data**: Geographic coordinates of production facility
- **Producer Information**: Verified details about the energy producer
- **Certification**: Third-party verification and compliance certificates
- **Vintage Year**: Year of energy production for compliance purposes

## Benefits

### For Renewable Energy Producers
- **Additional Revenue Stream**: Monetize the environmental attributes of clean energy
- **Market Access**: Direct access to buyers without intermediaries
- **Price Discovery**: Real-time market pricing for renewable energy credits
- **Global Reach**: Access to international carbon offset and renewable energy markets
- **Verification Support**: Streamlined process for third-party verification and certification

### For Credit Buyers
- **Transparency**: Complete visibility into renewable energy source and production details
- **Competitive Pricing**: Market-driven prices with multiple seller options
- **Instant Settlement**: Blockchain-based transactions with immediate credit transfer
- **Compliance Assurance**: Verified credits that meet regulatory and voluntary standards
- **Impact Tracking**: Detailed reporting on environmental benefits achieved

### For the Environment
- **Clean Energy Incentives**: Financial rewards for renewable energy production
- **Carbon Reduction**: Verifiable carbon offset opportunities for businesses and individuals
- **Market Efficiency**: Reduced friction in renewable energy credit trading
- **Transparency**: Immutable record of renewable energy production and consumption
- **Scale Acceleration**: Increased funding and support for renewable energy projects

## Smart Contract Functions

### Credit Token Contract
- `register-producer`: Apply for verified renewable energy producer status
- `mint-credits`: Create new REC tokens based on verified energy production
- `transfer-credits`: Send credits between addresses with compliance checks
- `verify-production`: Third-party verification of renewable energy generation
- `get-credit-details`: Retrieve detailed information about specific credits
- `update-producer-status`: Modify producer verification and compliance status
- `burn-credits`: Retire credits for carbon offset or compliance purposes

### Marketplace Contract
- `create-sell-order`: List renewable energy credits for sale
- `create-buy-order`: Place bid to purchase specific credits
- `execute-trade`: Complete transaction between buyer and seller
- `cancel-order`: Remove active buy or sell orders from marketplace
- `get-market-prices`: Retrieve current market pricing information
- `get-trading-history`: Access historical transaction data
- `calculate-fees`: Determine trading fees and platform costs

## Getting Started

### Prerequisites
- Clarinet CLI installed for local development and testing
- Stacks wallet for blockchain interaction and transaction signing
- Basic understanding of Clarity smart contract development

### Installation
1. Clone this repository to your local development environment
2. Navigate to the project directory
3. Run `clarinet check` to validate contract syntax and dependencies
4. Use `clarinet test` to execute comprehensive test suites
5. Deploy to testnet using `clarinet deploy` for integration testing

### Usage Examples

#### For Producers
```clarity
;; Register as renewable energy producer
(contract-call? .credit-token register-producer
  "Solar Farm LLC"
  "Solar"
  "123.456,-78.901"  ;; Coordinates
  u1000)             ;; Capacity in kW

;; Mint credits for energy production
(contract-call? .credit-token mint-credits
  u500    ;; 500 MWh
  "2024Q1" ;; Production period
  "TUV-CERT-12345") ;; Certification ID
```

#### For Buyers
```clarity
;; Browse and purchase credits
(contract-call? .marketplace create-buy-order
  u100   ;; Quantity (MWh)
  u1500  ;; Price per MWh in micro-STX
  "Solar") ;; Preferred energy source

;; Execute direct purchase
(contract-call? .marketplace execute-trade
  u12345) ;; Order ID
```

## Testing

The project includes comprehensive test suites covering:
- Producer registration and verification workflows
- Credit minting and transfer functionality
- Marketplace order creation and execution
- Fee calculations and revenue distribution
- Compliance checks and regulatory requirements
- Error handling and edge case scenarios

Run tests with:
```bash
clarinet test
```

## Compliance and Standards

RenewX supports multiple renewable energy standards:
- **Renewable Energy Certificate (REC)** standards
- **International REC (I-REC)** for global markets
- **Green-e Energy** certification requirements
- **EU Guarantees of Origin (GO)** compliance
- **Carbon offset standards** (VCS, Gold Standard)

## Security Considerations

- **Producer Verification**: Multi-step verification process for renewable energy producers
- **Data Integrity**: Immutable blockchain storage of production and transaction data
- **Compliance Monitoring**: Automated checks for regulatory and standard compliance
- **Fraud Prevention**: Third-party verification requirements for credit minting
- **Access Control**: Role-based permissions for sensitive operations

## Market Analytics

The platform provides comprehensive market data:
- **Real-time Pricing**: Current market prices by energy source and region
- **Trading Volumes**: Historical and current transaction volumes
- **Price Trends**: Market price movements over time
- **Supply Analysis**: Available credit inventory by source type
- **Demand Patterns**: Buyer behavior and market demand analysis

## Future Enhancements

- **IoT Integration**: Direct connection to renewable energy production meters
- **Advanced Analytics**: Machine learning for price prediction and market insights
- **Cross-Chain Support**: Multi-blockchain compatibility for broader market access
- **Mobile Applications**: Native mobile apps for producers and buyers
- **API Integration**: RESTful APIs for third-party system integration
- **Fractional Trading**: Support for micro-transactions and fractional credit ownership

## Regulatory Compliance

The platform is designed to support various regulatory frameworks:
- **RPS Compliance**: Renewable Portfolio Standard requirements
- **Carbon Markets**: Voluntary and compliance carbon credit markets
- **International Standards**: Cross-border renewable energy credit trading
- **Reporting Requirements**: Automated compliance reporting and documentation

## Contributing

We welcome contributions to the RenewX platform. Please review our contribution guidelines and development standards before submitting pull requests.

## License

This project is licensed under the MIT License - see the LICENSE file for complete details.

## Support

For technical support, marketplace inquiries, or partnership opportunities, please contact our development team through the project repository.

---

**Disclaimer**: This platform facilitates renewable energy credit trading for environmental and compliance purposes. Users should verify regulatory requirements in their jurisdiction before participating in credit transactions.