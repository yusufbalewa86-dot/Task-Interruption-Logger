# Task Interruption Logger

A decentralized system for tracking workplace interruptions and quantifying their hidden costs in developer productivity and focus time.

## Overview

Task Interruption Logger is a Clarity smart contract system built on the Stacks blockchain that helps teams understand and minimize the impact of context switching. By capturing interruption events and estimating their true cost in lost productivity, this system provides data-driven insights to improve focus and workflow efficiency.

## Problem Statement

Modern knowledge workers face constant interruptions—meetings, notifications, messages, and task switches—that fragment their attention and reduce productivity. Research shows that it takes an average of 23 minutes to fully regain focus after an interruption. These hidden costs compound throughout the day, significantly impacting overall productivity.

This project aims to:
- **Track interruptions** in real-time from various sources
- **Quantify lost focus time** using evidence-based metrics
- **Suggest protective shields** to minimize future disruptions
- **Provide transparency** through immutable blockchain records

## System Architecture

The Task Interruption Logger consists of two primary smart contracts:

### 1. Interrupt Capture Contract (`interrupt-capture.clar`)

Captures and stores context switch events from integrated tools and platforms.

**Key Features:**
- Records interruption events with timestamps
- Categorizes interruption types (meetings, messages, alerts, etc.)
- Tracks interruption sources and durations
- Maintains user-specific interruption histories
- Provides query capabilities for interruption analytics

**Core Data Structure:**
- Interruption ID
- User principal
- Timestamp (block height)
- Interruption type
- Source tool/platform
- Estimated recovery time
- Context metadata

### 2. Cost Estimator Contract (`cost-estimator.clar`)

Analyzes interruption data to calculate productivity costs and recommend protective strategies.

**Key Features:**
- Calculates focus time loss based on interruption patterns
- Estimates recovery time multipliers for different interruption types
- Aggregates daily/weekly/monthly productivity metrics
- Generates focus protection recommendations
- Provides cost reports in standardized units (focus-minutes lost)

**Core Functions:**
- Recovery time estimation algorithms
- Pattern analysis for chronic interruption sources
- Shield recommendation engine
- Productivity cost reporting

## Smart Contract Features

### Interrupt Capture
- `log-interruption`: Record a new interruption event
- `get-interruption`: Retrieve specific interruption details
- `get-user-interruptions`: Query all interruptions for a user
- `get-interruptions-by-type`: Filter interruptions by category
- `count-daily-interruptions`: Get interruption frequency metrics

### Cost Estimator
- `calculate-recovery-cost`: Compute focus time loss for an interruption
- `estimate-daily-impact`: Calculate total daily productivity cost
- `get-interruption-cost`: Retrieve cost analysis for specific event
- `suggest-shields`: Recommend protection strategies
- `generate-productivity-report`: Create comprehensive cost reports

## Technical Specifications

- **Language**: Clarity
- **Blockchain**: Stacks
- **Development Tool**: Clarinet
- **Contract Count**: 2 core contracts
- **Estimated Lines**: 150+ lines per contract
- **Dependencies**: None (no cross-contract calls or traits)

## Use Cases

1. **Individual Productivity Tracking**: Developers can monitor their own interruption patterns and identify focus killers
2. **Team Analytics**: Managers can understand team-wide interruption trends without invading privacy
3. **Tool Integration**: Connect with Slack, email, meeting tools, and IDEs to automatically capture interruptions
4. **Focus Time Protection**: Receive data-driven suggestions for "do not disturb" periods
5. **Productivity Reporting**: Generate metrics for retrospectives and productivity optimization

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for contract deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/yusufbalewa86-dot/Task-Interruption-Logger.git

# Navigate to project directory
cd Task-Interruption-Logger

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Local Development

```bash
# Start Clarinet console
clarinet console

# Deploy contracts locally
(contract-deploy 'interrupt-capture ...)
```

## Data Privacy

This system is designed with privacy in mind:
- Users control their own interruption data
- No personally identifiable information is required in interruption logs
- Data is stored on-chain but can be kept anonymous
- Users can choose what metadata to include in interruption records

## Future Enhancements

- Integration SDKs for popular development tools
- Machine learning models for personalized shield recommendations
- Team coordination features to synchronize focus time
- Gamification elements to encourage interruption reduction
- Cross-chain analytics aggregation

## Contributing

Contributions are welcome! Please feel free to submit issues, feature requests, or pull requests.

## License

MIT License - See LICENSE file for details

## Contact

For questions or support, please open an issue on GitHub or contact the development team.

---

**Built with Clarity on Stacks** 🔗
