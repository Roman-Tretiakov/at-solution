@JN @MenoraTrading @ConditionalPhoneRequestInIntakeBot @MEN-520
Feature: Conditional Phone Request in Intake TG Bot
       As a Telegram bot user
       I want to be asked for my phone number only when necessary
       So that I have a smoother conversation experience without redundant requests

@p1 @positive @smoke
Scenario: Request phone when contact reaches Interested status without phone
    Given Contact is chatting with Telegram bot
    And Contact has Telegram ID but no phone number in system
    When Contact status changes to "Interested"
    Then Bot requests phone number from contact
    And Logs event "phone_requested: status=Interested, phone_not_found"

@p1 @positive
Scenario: Request phone when contact reaches Ready for Agent status without phone
    Given Contact is chatting with Telegram bot
    And Contact has Telegram ID but no phone number in system
    When Contact status changes to "Ready for Agent"
    Then Bot requests phone number from contact
    And Logs event "phone_requested: status=Ready_for_Agent, phone_not_found"

@p2 @positive
Scenario: Skip phone request when phone already exists in system
    Given Contact is chatting with Telegram bot
    And Contact has existing phone number linked to Telegram ID
    When Contact status changes to "Interested" or "Ready for Agent"
    Then Bot does NOT request phone number
    And Continues conversation normally
    And Logs event "phone_skipped: phone_already_exists"

@p2 @positive
Scenario: Phone lookup by Telegram ID before request
    Given Contact with Telegram ID "123456789" is in system
    When System checks for existing phone number
    Then It queries database by Telegram ID
    And Returns phone number if found
    And Returns null if not found

@p3 @positive
Scenario: Handle phone number provision by contact
    Given Bot has requested phone number from contact
    When Contact provides valid phone number
    Then System updates contact record with phone number
    And Links phone to Telegram ID
    And Logs event "phone_provided: success"

@p2 @negative
Scenario: Handle invalid phone number provided by contact
    Given Bot has requested phone number from contact
    When Contact provides invalid phone number format
    Then Bot requests valid phone number again
    And Provides format examples if possible
    And Logs event "phone_provided: invalid_format"

@p3 @positive
Scenario: Contact refuses to provide phone number
    Given Bot has requested phone number from contact
    When Contact refuses or ignores the request
    Then Bot continues conversation without phone number
    And Contact remains in current status
    And Logs event "phone_refused: by_contact"

@p2 @positive
Scenario: Multiple status transitions with phone check
    Given Contact without phone number in system
    When Contact goes through status sequence:
        | From Status    | To Status        | Phone Requested |
        | Processing     | Interested       | Yes             |
        | Interested     | Ready for Agent  | No (already requested) |
    Then Bot requests phone only once at first eligible status
    And Does not repeat request on subsequent status changes

@p3 @positive
Scenario: Phone request timing and user experience
    Given Contact reaches eligible status for phone request
    When Bot prepares to request phone number
    Then Request is made naturally in conversation flow
    And Message is polite and explains purpose
    And Contact understands why phone is needed

@p2 @negative
Scenario: System unable to check phone by Telegram ID
    Given Database or connection issues occur
    When System attempts to check phone by Telegram ID
    Then System handles error gracefully
    And May defer phone request until system recovery
    And Logs error "phone_check_failed: system_error"

@p3 @positive
Scenario: Audit trail for phone request decisions
    Given Contact interacts with bot
    When Phone request decisions are made
    Then System maintains complete audit trail:
        | Event Type          | Logged Data                          |
        | Status change       | old_status, new_status, telegram_id  |
        | Phone check         | telegram_id, phone_found (true/false)|
        | Phone request       | decision (request/skip), reason      |
        | Phone provided      | phone_number, validation_result      |

@p2 @positive
Scenario: Integration with existing contact management
    Given Contact provides phone number to bot
    When Phone number is saved
    Then It appears in Contacts page with correct status
    And Telegram ID remains linked to phone number
    And All existing contact features work with new data

@p3 @positive
Scenario: Performance with high volume of status changes
    Given Multiple contacts changing status simultaneously
    When System processes phone request logic
    Then All contacts are handled correctly
    And No race conditions occur in phone checking
    And System maintains responsive performance