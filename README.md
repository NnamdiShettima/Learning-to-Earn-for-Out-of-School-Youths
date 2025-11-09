Learning-to-Earn Platform for Out-of-School Youths

A decentralized learning platform that rewards students with tokens and NFT certificates for completing educational tasks.

## 🌟 Features

- ✨ On-chain NFT certificates for completed courses
- 💰 Token rewards for task completion
- 📊 Progress tracking and reputation system
- 🏛️ DAO governance structure
- ⭐ Task rating system for community feedback
- 👥 Referral system for community growth

## 🔧 Smart Contract Functions

### For Administrators

- `create-task`: Create new learning tasks with rewards
- `set-admin`: Update contract administrator
- `set-dao-treasury`: Set DAO treasury address

### For Learners

- `submit-task-completion`: Submit completed tasks and receive certificates
- `get-task`: View task details
- `get-user-progress`: Check completion status
- `get-user-stats`: View learner statistics
- `rate-task`: Rate completed tasks (1-5 stars)
- `get-task-average-rating`: View average task rating
- `refer-user`: Refer new users to the platform
- `claim-referral-bonus`: Claim rewards for successful referrals
- `set-task-prerequisites`: Set prerequisite tasks for advanced learning paths
- `get-task-prerequisites`: View prerequisite requirements for tasks

## 🚀 Getting Started

1. Deploy the contract using Clarinet
2. Set up administrator and treasury addresses
3. Create learning tasks
4. Students can start completing tasks and earning rewards

## 💡 Usage Example

```clarity
;; Create a new task
(contract-call? .learning-to-earn create-task u1 "Introduction to Blockchain" "Learn the basics of blockchain technology" u100 u70)

;; Submit task completion
(contract-call? .learning-to-earn submit-task-completion u1 u85)

;; Rate a completed task
(contract-call? .learning-to-earn rate-task u1 u5)

;; Get average rating
(contract-call? .learning-to-earn get-task-average-rating u1)

;; Refer a new user
(contract-call? .learning-to-earn refer-user 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Claim referral bonus after referee completes a task
(contract-call? .learning-to-earn claim-referral-bonus 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Set prerequisites for a task
(contract-call? .learning-to-earn set-task-prerequisites u2 (list u1))

;; Get prerequisites for a task
(contract-call? .learning-to-earn get-task-prerequisites u2)
```

## 🤝 Contributing

Feel free to submit issues and enhancement requests!
```

Git commit message:
```
feat: Implement Learning-to-Earn smart contract with NFT certificates and rewards system
```

PR Title:
```
MVP: Learning-to-Earn Platform Smart Contract Implementation
```

PR Description:
```
This PR introduces the core smart contract for the Learning-to-Earn platform:

- Implements task creation and management
- Adds NFT certificate minting functionality
- Creates user progress tracking system
- Implements reward distribution logic
- Sets up basic DAO governance structure

The implementation focuses on core functionality while maintaining simplicity and security. Ready for initial testing and feedback.

Git commit message for Task Rating Feature:
```
feat: add task rating system for user feedback
```

PR Title for Task Rating Feature:
```
Add Task Rating System
```

PR Description for Task Rating Feature:
```
This PR introduces a task rating system to enhance user engagement and provide valuable feedback on task quality:

- Enables users to rate completed tasks on a 1-5 star scale
- Maintains accurate average ratings through efficient stat tracking
- Allows users to update their ratings dynamically
- Provides read-only access to task ratings for better decision-making

Key technical highlights:
- Efficient rating storage with separate maps for individual ratings and aggregated stats
- Safe arithmetic operations to prevent overflow and ensure accurate calculations
- User authorization checks to ensure only task completers can rate
- Clean, simple implementation that integrates seamlessly with existing functionality

This feature boosts community interaction and helps learners choose the most valuable tasks. 🚀 #blockchain #education #web3

Git commit message for Task Prerequisites Feature:
```
feat: introduce task prerequisites for structured learning paths
```

PR Title for Task Prerequisites Feature:
```
Introduce Task Prerequisites System
```

PR Description for Task Prerequisites Feature:
```
This PR revolutionizes the learning experience by introducing a sophisticated task prerequisites system that enables structured, progressive learning journeys. 🌟

Imagine learners building knowledge step-by-step, unlocking advanced challenges only after mastering foundational skills. This feature transforms our platform from simple task completion to a comprehensive educational ecosystem.

Key innovations include:
- **Prerequisite Mapping**: Administrators can now define up to 10 prerequisite tasks for any learning challenge
- **Smart Validation**: The system automatically prevents task submission unless all prerequisites are completed
- **Flexible Configuration**: Supports complex learning paths with multiple dependency layers
- **Seamless Integration**: Works harmoniously with existing progress tracking and reward mechanisms

Technical implementation highlights:
- Efficient prerequisite storage using Clarity's list data structures
- Optimized validation logic with minimal gas consumption
- Clean, modular code that maintains contract simplicity
- Comprehensive read-only access for frontend applications

This enhancement creates a more engaging and effective learning environment, ensuring learners progress through content in a logical, skill-building sequence. Perfect for creating certification programs, skill trees, and progressive educational curricula. 📚🔗 #blockchain #education #web3 #learning-paths
```

