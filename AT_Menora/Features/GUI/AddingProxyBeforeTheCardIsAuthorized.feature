@JN @MenoraTrading @AddingProxyBeforeTheCardIsAuthorized @MEN-9282
Feature: Adding a proxy before the card is authorized
       As a system administrator
       I want to connect Telegram accounts to the system with proxy configuration
       So that we can ensure secure and reliable communication through proper network channels

#Step-by-step authorization process with status tracking:
@p1 @positive @smoke
Scenario: Complete SIM card authorization with proxy when required
    Given System setting "Require proxy during onboarding" is ENABLED
    When Admin adds new SIM card with phone number "+380501234567"
    Then System executes step-by-step authorization:
        | Step | Description                          | Expected Status |
        | 1    | Create Telegram account entry        | In Progress → Done |
        | 2    | Attach SOCKS5 proxy credentials      | In Progress → Done |
        | 3    | Request SMS confirmation             | In Progress → Done |
        | 4    | Review status and complete setup     | In Progress → Done |
    And SIM card becomes available for messaging

#Conditional proxy steps based on system setting:
@p1 @positive
Scenario: Skip proxy steps when setting is disabled
    Given System setting "Require proxy during onboarding" is DISABLED
    When Admin adds new SIM card with phone number "+380501234567"
    Then System executes simplified authorization:
        | Step | Description                          | Expected Status |
        | 1    | Create Telegram account entry        | In Progress → Done |
        | 4    | Review status and complete setup     | In Progress → Done |
    And Steps 2 and 3 (proxy-related) are skipped
    And SIM card becomes available without proxy configuration

#Proxy credential validation and error handling:
@p2 @positive
Scenario: Handle proxy attachment with valid credentials
    Given Admin is at step 2 "Attach SOCKS5 proxy credentials"
    When Admin enters valid proxy details:
        | Field         | Value               |
        | Proxy Host    | proxy.example.com   |
        | Proxy Port    | 1080                |
        | Username      | proxyuser           |
        | Password      | proxypass           |
    Then System validates proxy connectivity
    And Marks step 2 as "Done"
    And Proceeds to SMS confirmation step

@p2 @negative
Scenario: Handle invalid proxy credentials during attachment
    Given Admin is at step 2 "Attach SOCKS5 proxy credentials"
    When Admin enters invalid proxy details:
        | Field         | Value               |
        | Proxy Host    | invalid-proxy.com   |
        | Proxy Port    | 9999                |
        | Username      | wronguser           |
        | Password      | wrongpass           |
    Then System detects proxy connection failure
    And Marks step 2 as "In Progress" with error
    And Shows specific error message "Proxy connection failed"
    And Prevents proceeding to next step until fixed

#Proxy reattachment after expiration:
@p3 @positive
Scenario: Reattach proxy after expiration
    Given Existing SIM card with expired proxy configuration
    When Admin selects "Reattach Proxy" option
    Then System returns to step 2 "Attach SOCKS5 proxy credentials"
    And Allows entering new proxy details
    And Validates new proxy connectivity
    And Updates proxy configuration without affecting other settings

#SMS confirmation process:
@p2 @positive
Scenario: Successful SMS confirmation after proxy attachment
    Given Step 2 (proxy attachment) is completed successfully
    When System reaches step 3 "Request SMS confirmation"
    Then SMS code is sent to the SIM card phone number
    And Admin can enter received code for verification
    And System validates code and marks step 3 as "Done"

@p2 @negative
Scenario: Handle SMS confirmation failures
    Given Step 2 (proxy attachment) is completed
    When System attempts SMS confirmation
    And SMS delivery fails or code is invalid
    Then System marks step 3 as "In Progress" with error
    And Provides "Resend SMS" option
    And Logs specific SMS delivery issue

#Real-time status monitoring:
@p3 @positive
Scenario: Monitor step status in real-time UI
    Given Admin is performing SIM card authorization
    When Viewing authorization progress
    Then Each step shows current status:
        | Status        | Visual Indicator |
        | In Progress   | Yellow/orange    |
        | Done          | Green            |
        | Error         | Red              |
    And Progress bar reflects current completion percentage

#Process cancellation and resumption:
@p2 @positive
Scenario: Cancel authorization process mid-way
    Given Admin is at step 2 "Attach SOCKS5 proxy credentials"
    When Admin clicks "Cancel Authorization"
    Then System cancels the entire process
    And Removes incomplete SIM card entry
    And Returns to SIM cards list view
    And No partial data remains in system

@p3 @positive
Scenario: Resume authorization after temporary failure
    Given Authorization failed at step 2 due to network issues
    When Admin returns to authorization process later
    Then System resumes from failed step (step 2)
    And Preserves previously entered valid data
    And Allows correction of failed step only

@p2 @negative
Scenario: Handle proxy requirement change during process
    Given Admin starts authorization with proxy requirement DISABLED
    When Another admin ENABLES "Require proxy during onboarding" during process
    Then System adapts to new setting immediately
    And Includes proxy steps in remaining authorization

#Bulk operations and multiple card handling:
@p3 @positive
Scenario: Multiple SIM card authorization with different proxy settings
    Given Two SIM cards being authorized simultaneously:
        | SIM Card | Proxy Required |
        | SIM-001  | Yes           |
        | SIM-002  | No            |
    When Both processes run concurrently
    Then Each follows appropriate step sequence
    And Proxy-required card goes through all 4 steps
    And Non-proxy card skips steps 2 and 3
    And No interference between processes

@p2 @positive
Scenario: Proxy configuration validation and testing
    Given Admin enters proxy credentials
    When System validates proxy configuration
    Then It performs:
        | Validation Type     | Action                      |
        | Host connectivity   | Ping proxy host            |
        | Port availability   | Test port 1080             |
        | Authentication      | Verify username/password   |
        | Telegram access     | Test Telegram API through proxy |
    And Provides detailed validation report

@p3 @positive
Scenario: Bulk proxy reconfiguration for multiple cards
    Given Multiple SIM cards use same proxy provider
    When Proxy provider changes credentials
    Then Admin can update proxy for all affected cards simultaneously
    And System processes bulk update with individual status tracking
    And Reports success/failure per card

@p2 @negative
Scenario: Handle proxy blacklisting or blocking
    Given Proxy server is blacklisted by Telegram
    When System attempts to use this proxy for authorization
    Then System detects blacklisting through connection errors
    And Marks step 2 as "Error" with specific message
    And Suggests alternative proxy providers