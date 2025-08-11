# EcoSphere - Environmental Impact Tracking System

A comprehensive environmental contribution tracking system designed for green DAOs on the Stacks blockchain. EcoSphere gamifies environmental action by tracking, rewarding, and incentivizing eco-friendly initiatives through a sophisticated smart contract system.

## 🌍 Overview

EcoSphere enables environmental organizations and DAOs to:
- Track and reward environmental contributions
- Manage conservation projects and initiatives
- Build community engagement through endorsements
- Maintain transparent impact scoring systems
- Incentivize long-term environmental commitment

## ✨ Key Features

### Guardian System
- **Registration**: Users register as environmental guardians
- **Impact Scoring**: Dynamic scoring based on activities and participation
- **Profile Tracking**: Comprehensive metrics including projects launched, conservation actions, and community endorsements
- **Decay Mechanism**: Impact scores naturally decay over time to encourage ongoing participation

### Project Management
- **Project Registry**: Decentralized project creation and tracking
- **Status Management**: Admin-controlled project success/failure designation
- **Action Tracking**: Monitor conservation actions per project
- **Creator Recognition**: Bonus rewards for successful project completion

### Reward System
- **Multi-tier Actions**: Different reward structures for projects, conservation, and missions
- **Weighted Impact**: Activity bonuses for highly active guardians
- **Participation Rates**: Track and reward consistent engagement
- **Community Endorsements**: Peer-to-peer recognition system

## 📊 Data Structures

### Guardian Profile
```clarity
{
    impact-score: uint,              // Current environmental impact score
    projects-launched: uint,         // Total projects created
    conservation-actions: uint,      // Conservation activities completed
    last-eco-activity: uint,         // Block height of last activity
    green-missions: uint,            // Special mission completions
    successful-projects: uint,       // Successfully completed projects
    action-participation-rate: uint, // Participation percentage
    community-endorsements: uint     // Peer endorsements received
}
```

### Project Registry
```clarity
{
    creator: principal,     // Project creator's address
    status: string-ascii,   // "active", "successful", or "failed"
    action-count: uint,     // Number of conservation actions
    created-at: uint        // Creation block height
}
```

### Action Rewards
```clarity
{
    base-impact: uint,         // Base reward points
    multiplier: uint,          // Activity multiplier
    minimum-threshold: uint    // Minimum actions required
}
```

## 🚀 Public Functions

### Guardian Registration
```clarity
(register-guardian)
```
Registers the caller as a new environmental guardian with initialized metrics.

### Project Management
```clarity
(launch-project (project-id uint))
```
Creates a new environmental project and awards impact points to the creator.

```clarity
(record-conservation (project-id uint))
```
Records a conservation action for an active project, updating guardian metrics and project counters.

```clarity
(update-project-status (project-id uint) (new-status (string-ascii 12)))
```
**Admin only.** Updates project status to "successful" or "failed", awarding bonus points for successful completions.

### Community Features
```clarity
(endorse-guardian (guardian principal))
```
Allows guardians to endorse peers, providing bonus impact points and community recognition.

### Administrative
```clarity
(adjust-reward-parameters 
    (action-type (string-ascii 24)) 
    (base-impact uint) 
    (multiplier uint) 
    (minimum-threshold uint))
```
**Admin only.** Adjusts reward parameters for different action types.

## 📖 Read-Only Functions

### Profile & Data Access
```clarity
(get-guardian-profile (guardian principal))
(get-project-data (project-id uint))
(get-action-rewards (action-type (string-ascii 24)))
```

### Impact Calculation
```clarity
(get-current-impact (guardian principal))
```
Calculates current impact score including decay, participation bonuses, and success rewards.

## 🎯 Action Types & Rewards

| Action Type | Base Impact | Multiplier | Min Threshold |
|-------------|-------------|------------|---------------|
| Project     | 10 points   | 2x         | 5 actions     |
| Conservation| 5 points    | 1x         | 10 actions    |
| Mission     | 15 points   | 3x         | 3 actions     |

## 🧮 Scoring Mechanics

### Impact Calculation
- **Base Points**: Earned through actions (projects, conservation, missions)
- **Activity Bonus**: 2x multiplier for guardians with 10+ actions
- **Participation Bonus**: 50 points for >75% participation rate
- **Success Bonus**: 25 points per successful project
- **Project Completion**: 50 bonus points for successful projects
- **Endorsement Reward**: 5 points per community endorsement

### Decay System
- Impact scores decay over time based on inactivity
- Decay rate: 1 point per 1000 blocks of inactivity
- Minimum impact: 10% of original score
- Encourages consistent environmental engagement

## ⚙️ Configuration

### Constants
- `max-project-id`: 1,000,000 (maximum project ID)
- `max-impact-points`: 1,000 (maximum points per action)
- `eco-admin`: Contract deployer (administrative privileges)

### Error Codes
- `u100`: Admin-only function
- `u101`: Guardian profile not found
- `u102`: Access denied
- `u103`: Invalid impact value
- `u104`: Invalid parameter
- `u111`: Invalid project ID
- `u112`: Invalid action type

## 🛡️ Security Features

### Input Validation
- Project ID bounds checking (1 to 1,000,000)
- Impact points limits (≤1,000 per action)
- Action type validation
- Status verification for project operations

### Access Control
- Admin-only functions for sensitive operations
- Self-endorsement prevention
- Project creator verification
- Active project status requirements

### Data Integrity
- Duplicate project ID prevention
- State consistency checks
- Overflow protection in calculations
- Proper error handling throughout

## 🏗️ Deployment & Usage

### Prerequisites
- Stacks blockchain access
- Clarity smart contract deployment capability
- Principal addresses for admin and users

### Deployment Steps
1. Deploy contract to Stacks blockchain
2. Admin initializes reward parameters (pre-configured)
3. Users register as guardians
4. Begin creating projects and recording actions

### Integration Examples

**Register as Guardian:**
```clarity
(contract-call? .ecosphere register-guardian)
```

**Launch Environmental Project:**
```clarity
(contract-call? .ecosphere launch-project u1001)
```

**Record Conservation Action:**
```clarity
(contract-call? .ecosphere record-conservation u1001)
```

**Check Impact Score:**
```clarity
(contract-call? .ecosphere get-current-impact 'SP123...ABC)
```

## 🌱 Use Cases

### Environmental DAOs
- Track member contributions to environmental causes
- Incentivize participation in conservation projects
- Measure organizational environmental impact
- Distribute governance tokens based on environmental engagement

### Conservation Organizations
- Monitor field work and conservation activities
- Reward volunteers and staff for environmental actions
- Track project success rates and impact metrics
- Build community around environmental initiatives

### Green Finance
- Environmental impact scoring for DeFi protocols
- Carbon credit tracking and verification
- Sustainable project funding mechanisms
- Impact-based token distribution

## 📈 Roadmap

### Phase 1 (Current)
- ✅ Core guardian and project systems
- ✅ Impact scoring and rewards
- ✅ Community endorsement features
- ✅ Administrative controls

### Phase 2 (Planned)
- 🔄 Carbon credit integration
- 🔄 Cross-chain compatibility
- 🔄 Advanced analytics dashboard
- 🔄 Mobile app integration

### Phase 3 (Future)
- 🔄 AI-powered impact verification
- 🔄 Satellite data integration
- 🔄 Corporate ESG reporting tools
- 🔄 Global impact marketplace

## 🤝 Contributing

We welcome contributions to EcoSphere! Please consider:
- Environmental impact verification methods
- Additional action types and reward mechanisms
- Integration with external environmental data sources
- User interface and experience improvements