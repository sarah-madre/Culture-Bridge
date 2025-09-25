# Culture Bridge - Cross-Cultural Exchange with Language Learning

A decentralized platform built on the Stacks blockchain that connects language learners with native speakers for cultural exchange and language practice sessions.

## Overview

Culture Bridge enables users to:
- Register as language learners or native speakers
- Schedule and conduct paid language exchange sessions
- Share cultural content and experiences
- Rate and review language partners
- Build reputation within the community

## Features

### 🌍 User Management
- **User Registration**: Create profiles with native language, learning preferences, and cultural background
- **Reputation System**: Track ratings, completed sessions, and reputation scores
- **Cultural Interests**: Connect with users based on shared interests and cultural topics

### 💬 Language Exchange Sessions
- **Session Creation**: Teachers can create sessions for specific languages and topics
- **Session Booking**: Learners can accept and pay for sessions
- **Automatic Payments**: Secure STX transfers with platform fees
- **Session Completion**: Both parties can mark sessions as completed
- **Review System**: Rate sessions on language help and cultural exchange quality

### 📚 Cultural Sharing
- **Cultural Posts**: Share stories, traditions, and cultural insights
- **Community Engagement**: Like and interact with cultural content
- **Language-Specific Content**: Posts tagged by language and cultural topic

## Smart Contract Structure

### Data Maps

- **`users`**: User profiles with language preferences and reputation data
- **`sessions`**: Language exchange session details and status
- **`session-reviews`**: Ratings and reviews for completed sessions
- **`cultural-posts`**: Community-shared cultural content
- **`post-likes`**: User interactions with cultural posts

### Key Functions

#### Public Functions

**User Management:**
```clarity
(register-user name native-language learning-languages cultural-background interests)
```
Register a new user profile with language preferences and cultural interests.

**Session Management:**
```clarity
(create-session learner-wallet language topic duration-minutes price scheduled-time)
(accept-session session-id)
(complete-session session-id)
(rate-session session-id rating review cultural-rating language-rating)
```

**Cultural Sharing:**
```clarity
(create-cultural-post title content cultural-topic language)
(toggle-post-like post-id)
```

#### Read-Only Functions

```clarity
(get-user user-id)
(get-session session-id)
(get-cultural-post post-id)
(has-user-liked-post post-id user-id)
(get-platform-fee)
```

## Usage Examples

### 1. Register as a User
```javascript
// Register as a Spanish native speaker learning English
await contractCall({
  contractName: "culture-bridge",
  functionName: "register-user",
  functionArgs: [
    "Maria Garcia",
    "Spanish",
    ["English", "French"],
    "Mexican",
    ["cooking", "music", "travel"]
  ]
});
```

### 2. Create a Language Session
```javascript
// Create a 60-minute Spanish conversation session
await contractCall({
  contractName: "culture-bridge",
  functionName: "create-session",
  functionArgs: [
    learnerWalletAddress,
    "Spanish",
    "Daily Conversations",
    60,
    500000, // 0.5 STX
    scheduledTimestamp
  ]
});
```

### 3. Accept and Pay for Session
```javascript
await contractCall({
  contractName: "culture-bridge",
  functionName: "accept-session",
  functionArgs: [sessionId]
});
```

### 4. Share Cultural Content
```javascript
await contractCall({
  contractName: "culture-bridge",
  functionName: "create-cultural-post",
  functionArgs: [
    "Day of the Dead Traditions",
    "In Mexico, we celebrate Día de los Muertos...",
    "Mexican Traditions",
    "Spanish"
  ]
});
```

## Economic Model

### Platform Fees
- **Default Fee**: 1 STX per session
- **Payment Flow**: Learners pay (session price + platform fee) → Platform keeps fee → Teacher receives session price
- **Admin Control**: Contract owner can adjust platform fees

### Rating System
- **Scale**: 1-5 stars (stored as 10-50 for precision)
- **Categories**: Overall rating, cultural exchange quality, language help effectiveness
- **Reputation**: Weighted average of all received ratings

## Session Lifecycle

1. **Creation**: Teacher creates session with topic, duration, and price
2. **Pending**: Session awaits learner acceptance and payment
3. **Active**: Payment received, session can be conducted
4. **Completed**: Either party marks session as finished
5. **Reviewed**: Participants rate each other (optional)

## Error Codes

- `u100`: Owner-only function called by non-owner
- `u101`: Requested resource not found
- `u102`: Resource already exists (e.g., user re-registration)
- `u103`: Insufficient payment for session
- `u104`: Unauthorized action
- `u105`: Session has expired
- `u106`: Invalid rating value (must be 10-50)

## Admin Functions

### Platform Management
```clarity
(set-platform-fee new-fee)          // Update platform fee
(admin-cancel-session session-id)   // Emergency session cancellation
```

## Security Features

- **Access Control**: Functions verify user authorization
- **Payment Validation**: Ensures proper STX transfers
- **Session State**: Prevents invalid state transitions
- **Rating Bounds**: Validates rating values within acceptable range

## Development Setup

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) for local development
- Stacks wallet for testnet/mainnet deployment

### Local Testing
```bash
# Check contract syntax
clarinet check

# Run unit tests
clarinet test

# Start local development environment
clarinet integrate
```

### Deployment
```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Specifications

- **Language**: Clarity
- **Blockchain**: Stacks
- **Token**: STX for payments
- **Storage**: On-chain maps for all data

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For questions or support, please open an issue on the GitHub repository or reach out to the development team.

---

**Note**: This is a smart contract for educational and demonstration purposes. Please conduct thorough testing and security audits before deploying to mainnet.