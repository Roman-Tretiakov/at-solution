@JN @MenoraTrading @BotDowntimeRecovery @MEN-448
Feature: Bot Downtime Recovery (Missed Updates Sync)
       As a Telegram bot user
       I want my messages to be processed even during bot downtime
       So that I don't miss responses and have continuous conversation experience

@p1 @positive @smoke
Scenario: Detect bot downtime period and missed messages
    Given Bot was unavailable from 10:00 to 11:00 due to server maintenance
    When Bot comes back online at 11:00
    Then System automatically detects downtime period: 10:00-11:00
    And Checks Telegram API for missed updates during this period
    And Identifies messages from clients during downtime

@p1 @positive
Scenario: Retrieve missed messages after bot recovery
    Given Bot detects downtime period with missed messages
    When System connects to Telegram API
    Then It retrieves all missed messages with metadata:
        | Message Field | Retrieved |
        | Message text  | Yes       |
        | Sender ID     | Yes       |
        | Timestamp     | Yes       |
        | Chat ID       | Yes       |
    And Messages are stored in recovery queue

@p2 @positive
Scenario: Process missed messages through AI model
    Given Missed messages are retrieved and stored
    When System processes recovery queue
    Then Each message is sent to AI model (MD bot) for response generation
    And AI generates appropriate responses based on conversation context
    And Responses follow normal conversation flow

@p1 @positive
Scenario: Send AI-generated responses for missed messages
    Given AI model has generated responses for missed messages
    When System sends responses to clients
    Then Messages are delivered with appropriate timing
    And Response includes context awareness of delay
    And Conversation continues seamlessly

@p3 @positive
Scenario: Handle multiple missed messages from same client
    Given Client sent 5 messages during bot downtime:
        | Time     | Message           |
        | 10:05    | "Hello?"         |
        | 10:10    | "Are you there?" |
        | 10:15    | "I need help"    |
        | 10:20    | "With prices"    |
        | 10:25    | "For wheat"      |
    When System processes recovery
    Then AI model receives consolidated context
    And Generates comprehensive response addressing all messages
    And Avoids sending multiple separate responses

@p2 @positive
Scenario: Maintain conversation context during recovery
    Given Client had active conversation before downtime
    When Processing missed messages after recovery
    Then System includes pre-downtime conversation history
    And AI model maintains context awareness
    And Responses are coherent with previous discussion

@p3 @positive
Scenario: Recovery performance with large message volume
    Given 1000+ missed messages across multiple clients during downtime
    When System performs recovery process
    Then All messages are processed within 15 minutes
    And AI model handles batch processing efficiently
    And System remains stable during recovery

@p2 @negative
Scenario: Handle very long downtime periods
    Given Bot was offline for 48 hours
    When System attempts recovery
    Then It processes messages in chronological batches
    And May prioritize recent messages if resource constrained
    And Logs recovery progress for monitoring

@p3 @positive
Scenario: Recovery status monitoring and reporting
    Given Bot recovery process is running
    When Administrator checks system status
    Then Recovery dashboard shows:
        | Metric                 | Displayed |
        | Missed messages count  | Yes       |
        | Processed count        | Yes       |
        | Recovery progress      | Yes       |
        | Estimated completion   | Yes       |
        | Any errors             | Yes       |

@p3 @positive
Scenario: Message deduplication during recovery
    Given Some messages might be partially processed before downtime
    When System retrieves missed messages
    Then It checks for duplicates against existing conversation history
    And Avoids processing the same message multiple times
    And Ensures each message is processed exactly once

@p2 @negative
Scenario: Handle recovery when AI model is unavailable
    Given Bot is recovered but AI model is still down
    When System attempts to process missed messages
    Then It queues messages for later processing
    And Retries AI model connection periodically
    And Logs AI model availability status

@p3 @positive
Scenario: Recovery after planned maintenance
    Given Bot downtime was scheduled for maintenance
    When System comes back online
    Then Recovery process starts automatically
    And No manual intervention required
    And Maintenance window is accounted for in logs

@p2 @positive
Scenario: Integration with existing message storage
    Given Missed messages are processed during recovery
    When Responses are sent to clients
    Then All messages are stored in conversation history
    And Appear in dashboard as normal conversations
    And No data loss occurs

@p3 @positive
Scenario: Recovery with different message types
    Given Various message types were sent during downtime:
        | Message Type    | Handled |
        | Text messages   | Yes     |
        | Images          | Yes     |
        | Documents       | Yes     |
        | Voice messages  | Yes     |
    When System performs recovery
    Then All message types are processed appropriately
    And AI model handles different content types correctly