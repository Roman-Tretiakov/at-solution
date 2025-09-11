@JN @MenoraTrading @ChangeTheTimeoutMessage @MEN-441
Feature: Change the "timeout" message
       As a bot user
       I want to see friendly and humorous timeout messages
       So that I have a better experience when the system experiences delays

@p1 @positive @smoke
Scenario: Telegram bot displays random timeout message
    Given User is chatting with Telegram bot
    When MD response contains "Request failed by timeout" error
    Then Bot displays one of the random friendly messages:
        | Message                                        |
        | Ой, повис... сейчас перезагрузюсь и напишу     |
        | Минутку, ловлю вайфай на балконе               |
        | Кофе кончился… без него тяжело думать          |
        | Немножко задумался над ответом... скоро буду!  |
        | Дайте секундочку, ищу вдохновение              |
    And Original technical error message is hidden

@p1 @positive
Scenario: Viber bot displays random timeout message
    Given User is chatting with Viber bot
    When MD response contains "Request failed by timeout" error
    Then Bot displays random friendly timeout message
    And Message format is appropriate for Viber platform
    And Technical details are hidden from user

@p1 @positive
Scenario: WhatsApp bot displays random timeout message
    Given User is chatting with WhatsApp bot
    When MD response contains "Request failed by timeout" error
    Then Bot displays random friendly timeout message
    And Message format is appropriate for WhatsApp platform
    And User sees only user-friendly response

@p2 @positive
Scenario: Random message selection from predefined list
    Given Multiple timeout errors occur
    When System selects timeout messages
    Then Messages are randomly chosen from predefined list
    And Distribution is approximately even over multiple occurrences
    And No single message repeats excessively

@p3 @positive
Scenario: Message rotation ensures variety
    Given User experiences multiple timeouts in same session
    When Timeout messages are displayed
    Then System ensures message variety
    And Avoids showing same message consecutively
    And Cycles through all available options

@p2 @negative
Scenario: Normal responses without timeout are unaffected
    Given User is chatting with bot
    When MD response is successful (no timeout error)
    Then System displays normal response content
    And No timeout messages are shown
    And Conversation continues normally

@p3 @positive
Scenario: Timeout message localization support
    Given User has different language preference
    When Timeout error occurs
    Then System displays timeout message in user's language
    And Maintains friendly and humorous tone
    And All 5 message variants are available in each language

@p2 @positive
Scenario: Timeout message performance impact
    Given System experiences timeout error
    When Selecting and displaying random message
    Then Process adds minimal overhead (less than 100ms)
    And Does not exacerbate timeout situation
    And Response time remains acceptable

@p3 @positive
Scenario: Timeout message logging for debugging
    Given Timeout error occurs
    When System displays user-friendly message
    Then Original "Request failed by timeout" error is logged internally
    And Technical details are available for developers
    And User sees only friendly version

@p2 @negative
Scenario: Empty message list fallback
    Given Predefined message list is empty or unavailable
    When Timeout error occurs
    Then System uses default friendly message
    And Does not show technical error to user
    And Logs warning about empty message list

@p3 @positive
Scenario: Message list configuration updates
    Given Admin updates timeout message list
    When New timeout error occurs
    Then System uses updated message list
    And Changes take effect immediately
    And No restart required

@p2 @positive
Scenario: Multi-session timeout handling
    Given Multiple users experience timeouts simultaneously
    When System processes timeout errors
    Then Each user receives appropriate random message
    And Messages are independent across sessions
    And System handles concurrent requests efficiently