@JN @MenoraTrading @MessageSendingIntervalConfigurator @MEN-9284
Feature: Message Sending Interval Configurator
       As a system administrator
       I want to configure message sending intervals for mass campaigns
       So that I can optimize delivery timing and avoid rate limiting while maintaining performance

@p1 @positive @smoke
Scenario: Access Conversation Start Delay Settings in General Settings
    Given User with Admin role is logged in
    When User navigates to Settings page and selects General settings tab
    Then "Conversation Start Delay Settings" section is visible
    And Contains "Enable Delay" toggle switch
    And Contains delay parameter fields:
        | Field               |
        | Base Time Unit (ms) |
        | Minimum Multiplier  |
        | Maximum Multiplier  |

@p1 @positive
Scenario: Enable and configure delay with valid parameters
    Given User is in Conversation Start Delay Settings
    When User enables "Enable Delay" toggle
    And Sets parameters:
        | Parameter          | Value |
        | Base Time Unit (ms)| 1000  |
        | Minimum Multiplier | 1     |
        | Maximum Multiplier | 5     |
    And Clicks "Save Settings"
    Then System displays "Settings saved successfully"
    And Calculated delay shows: "from 1 to 5 seconds"
    And Configuration is applied to mass sending

@p2 @positive
Scenario: Disable delay functionality
    Given Delay settings are currently enabled
    When User disables "Enable Delay" toggle
    And Clicks "Save Settings"
    Then System saves disabled state
    And Mass sending operates without artificial delays
    And Conversations start immediately when resources available

@p2 @negative
Scenario: Attempt to save with invalid base time unit
    Given User is configuring delay settings
    When User sets invalid Base Time Unit values:
        | Value | Expected Result          |
        | 0     | Validation error        |
        | -100  | Validation error        |
        | 999999| Possible validation warning |
    Then System shows validation error message
    And "Save Settings" button is disabled
    And Calculated delay does not update

@p2 @negative
Scenario: Attempt to save with invalid multiplier range
    Given User is configuring delay settings
    When User sets multipliers where Minimum > Maximum:
        | Minimum Multiplier | Maximum Multiplier |
        | 10                 | 5                  |
    Then System shows validation error "Minimum cannot exceed Maximum"
    And "Save Settings" button is disabled
    And Calculated delay shows error state

@p3 @positive
Scenario: Real-time delay calculation display
    Given User is adjusting delay parameters
    When User changes parameter values:
        | Base Time Unit | Min Multiplier | Max Multiplier | Expected Calculation |
        | 1000           | 1              | 3              | 1-3 seconds         |
        | 500            | 2              | 4              | 1-2 seconds         |
        | 2000           | 1              | 1              | 2 seconds           |
    Then Calculated delay updates in real-time
    And Display format is clear and user-friendly

@p2 @positive
Scenario: Apply configured delay in mass sending campaigns
    Given Delay settings are configured with 1000ms base and 2-5 multipliers
    When System processes mass sending to 100 contacts
    Then System applies random delay between 2-5 seconds between conversation starts
    And Delay is applied per conversation, not per message batch
    And Actual timing matches configured parameters

@p3 @positive
Scenario: Performance impact with different delay settings
    Given Various delay configurations:
        | Base Time | Min Multiplier | Max Multiplier | Expected Performance |
        | 500       | 1              | 2              | Fast                |
        | 2000      | 3              | 6              | Slow                |
        | 0 (disabled) | -           | -              | Maximum             |
    When Running mass sending campaigns
    Then System maintains stability and avoids rate limiting
    And Campaign completion time scales with delay settings

@p2 @positive
Scenario: Settings persistence after system restart
    Given Delay settings are configured and saved
    When System undergoes restart or maintenance
    Then After restart, settings remain configured as saved
    And Mass sending continues using saved delay parameters
    And No reset to default occurs

@p3 @positive
Scenario: Role-based access to delay settings
    Given Different user roles exist in system
    When Users access Conversation Start Delay Settings:
        | User Role | Access Level     |
        | Admin     | Read and Write  |
        | Manager   | Read Only       |
        | Agent     | No Access       |
    Then Permission system enforces appropriate access levels
    And Unauthorized users see disabled or hidden settings

@p2 @negative
Scenario: Handle extremely large delay values
    Given User sets very large delay parameters:
        | Parameter          | Value  |
        | Base Time Unit (ms)| 60000  |
        | Minimum Multiplier | 10     |
        | Maximum Multiplier | 20     |
    When System calculates delay
    Then Calculated delay shows: "from 10 to 20 minutes"
    And System may show warning about long delays
    But Settings can still be saved if within technical limits

@p3 @positive
Scenario: Integration with existing rate limiting systems
    Given Platform has existing rate limiting mechanisms
    When Configured delay is applied
    Then System coordinates with existing rate limits
    And No conflicts occur between different timing systems
    And Overall system stability is maintained

@p2 @positive
Scenario: Reset to default settings
    Given Custom delay settings are configured
    When User clicks "Reset to Defaults" button
    Then Settings return to default values:
        | Parameter          | Default Value |
        | Enable Delay       | Disabled      |
        | Base Time Unit (ms)| 1000          |
        | Minimum Multiplier | 1             |
        | Maximum Multiplier | 3             |
    And Changes can be saved