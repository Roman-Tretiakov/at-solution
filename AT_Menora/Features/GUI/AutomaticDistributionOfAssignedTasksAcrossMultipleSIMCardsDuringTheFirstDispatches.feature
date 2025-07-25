@JN @MenoraTrading @AutomaticDistributionOfAssignedTasksAcrossMultipleSIMCardsDuringTheFirstDispatches @MEN-343
Feature: Automatic distribution of assigned tasks across multiple SIM cards
       As a system administrator
       I want an intelligent load balancing system for SIM cards
       So that we can prevent Telegram account blocking while maintaining optimal performance

@p1 @positive @smoke
Scenario: Select least loaded SIM card for new conversation
    Given 3 active SIM cards with load scores:
    | SIM ID | LoadScore |
    | SIM1   | 5.2       |
    | SIM2   | 3.8       |
    | SIM3   | 7.1       |
    When System needs to start a new MESSAGING conversation
    Then System selects SIM2 (lowest load score)
    And SIM2's load score increases by 3.0 (new score: 6.8)

@p1 @positive
Scenario: Filter out flooded SIM cards
    Given 3 SIM cards with statuses:
    | SIM ID | Status    | LoadScore |
    | SIM1   | Active    | 4.0       |
    | SIM2   | Flooded   | 12.5      |
    | SIM3   | Active    | 6.2       |
    When System needs to perform a CHECKING operation
    Then System excludes SIM2 (flooded status)
    And Selects between SIM1 and SIM3 based on load scores

@p2 @positive
Scenario: Apply speed penalty for rapid successive operations
    Given SIM1 with current load score 5.0
    When System performs 2 contact checks within 10 seconds
    Then System adds speed penalty (7-10 points)
    And SIM1's load score becomes 12.0-15.0
    And SIM1 is temporarily deprioritized for new tasks

@p2 @positive
Scenario: Automatic load score reduction over time
    Given SIM1 with current load score 15.0
    When 1 hour passes without new activity
    Then System reduces load score by 20% (new score: 12.0)
    And After 1 week reduces score by additional 50% (new score: 6.0)

@p1 @positive
Scenario: Enforce daily conversation limits
    Given SIM1 has conducted 99 conversations today
    And SIM2 has conducted 50 conversations today
    When System needs to start a new conversation
    Then System selects SIM2 (under daily limit)
    And Prevents assignment to SIM1 (approaching 100 limit)

@p2 @positive
Scenario: Composite score calculation with bonuses
    Given 2 SIM cards with parameters:
    | SIM ID | LoadScore | DailyChecks | LastActive |
    | SIM1   | 8.0       | 50          | 2h ago     |
    | SIM2   | 6.0       | 180         | 5m ago     |
    When System calculates composite scores for CHECKING
    Then System applies inactivity bonus to SIM1
    And Selects SIM1 despite higher base load score

@p3 @positive
Scenario: Automatic recovery from flooded state
    Given SIM1 in "Flooded" state with score 25.0
    When System detects 24h passed since flooding
    And Score reduced below 10.0 through decay
    Then System automatically changes status to "Active"
    And SIM1 becomes available for new tasks

@p2 @negative
Scenario: Reject task when all SIM cards at limit
    Given All SIM cards have reached daily limits:
    | SIM ID | ConvToday | ChecksToday |
    | SIM1   | 100       | 200         |
    | SIM2   | 100       | 200         |
    When System attempts to assign new conversation
    Then System rejects task with "All SIMs at capacity" alert
    And Suggests scheduling for next day

@p1 @positive
Scenario Outline: Different operation types affect scores differently
    Given SIM1 with initial load score 5.0
    When System performs <operation_type>
    Then SIM1's load score increases by <score_increase>
    
Examples:
    | operation_type       | score_increase |
    | Start conversation   | 3.0            |
    | Send message         | 0.8            |
    | Contact check (fast) | 0.5            |
    | Contact check (full) | 1.0            |

@p3 @positive
Scenario: Gradual return from penalty state
    Given SIM1 with penalty score 20.0 (violated intervals)
    When System performs normal operations:
    | Time Elapsed | Operation        | Expected Score |
    | 0h           | -                | 20.0           |
    | 1h           | No activity      | 16.0           |
    | 3h           | 2 valid checks   | 14.4           |
    | 24h          | -                | 10.0           |
    Then System gradually reduces penalty impact
    And Returns SIM1 to normal rotation

@p2 @positive
Scenario: Smart selection during peak loads
    Given 5 SIM cards with varying loads:
    | SIM ID | LoadScore | DailyUsed | Status   |
    | SIM1   | 18.0      | 90%       | Active   |
    | SIM2   | 22.0      | 95%       | Warning  |
    | SIM3   | 12.0      | 60%       | Active   |
    | SIM4   | 8.0       | 40%       | Active   |
    | SIM5   | 6.0       | 30%       | Active   |
    When System processes batch of 50 contact checks
    Then System distributes tasks proportionally:
    | SIM ID | Expected Tasks |
    | SIM4   | ~15            |
    | SIM5   | ~20            |
    | SIM3   | ~10            |
    | Others | ~5             |

@p3 @positive
Scenario: Handle new SIM card introduction
    Given New SIM card added to system
    When First task assignment occurs
    Then System assigns initial baseline score (5.0)
    And Gradually increases workload as reliability confirmed

@p3 @negative
Scenario: Reject invalid operations
    Given SIM1 with load score 5.0
    When System attempts impossible operation (e.g., 10 convs/minute)
    Then System rejects operation before assignment
    And Triggers flood protection alert
    And Does not affect SIM1's load score

@p2 @positive
Scenario: Weekend/holiday load adjustments
    Given Current day is weekend
    And Weekend load factor configured to 0.7
    When System calculates load scores
    Then Applies 30% reduction to all thresholds
    And Allows 30% more operations before penalties