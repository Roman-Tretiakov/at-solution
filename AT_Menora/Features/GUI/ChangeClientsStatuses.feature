@JN @MenoraTrading @ChangeClientsStatuses @ASK-9312
Feature: Change clients statuses to new status system
       As a system user
       I want to see contacts with new status categories and color coding
       So that I can better prioritize and manage customer relationships

@p1 @positive @smoke
Scenario Outline: Contact transitions from UnAssigned to Queue for 1st Message during mass sending
    Given Contact with phone number "+380501234567" has "UnAssigned" status (black color)
    And Mass sending campaign is created for <messenger>
    When Contact is added to sending queue
    Then Contact status changes to "Queue for 1st Message" (black color)
    And Status indicates SIM card not yet assigned
    Examples:
        | messenger |
        | Telegram  |
        | Viber     |
        | WhatsApp  |

@p1 @positive
Scenario Outline: Contact transitions to New status after first message delivery
    Given Contact has "Queue for 1st Message" status
    And Mass sending campaign is running for <messenger>
    When System successfully delivers first message to contact
    Then Contact status changes to "New" (green color)
    And Conversation with contact begins
    Examples:
        | messenger |
        | Telegram  |
        | Viber     |
        | WhatsApp  |

@p2 @positive
Scenario Outline: MD bot upgrades contact to Med Priority status
    Given Contact has "New" status in <messenger> conversation
    When MD bot detects basic interest or response from contact
    Then Contact status automatically changes to "Med Priority" (green color)
    And Contact requires further warming up
    Examples:
        | messenger |
        | Telegram  |
        | Viber     |
        | WhatsApp  |

@p2 @positive
Scenario Outline: MD bot upgrades contact to High Priority status
    Given Contact has "Med Priority" status in <messenger> conversation
    When MD bot detects active interaction and high potential
    Then Contact status automatically changes to "High Priority" (green color)
    And Contact deserves quick attention
    Examples:
        | messenger |
        | Telegram  |
        | Viber     |
        | WhatsApp  |

@p1 @positive
Scenario Outline: MD bot upgrades contact to Ready for Agent status
    Given Contact has "High Priority" status in <messenger> conversation
    When MD bot determines contact is ready for deal discussion
    Then Contact status automatically changes to "Ready for Agent" (green color)
    And Contact is prepared for manager interaction
    Examples:
        | messenger |
        | Telegram  |
        | Viber     |
        | WhatsApp  |

@p2 @positive
Scenario Outline: Manager takes contact in work
    Given Contact has "Ready for Agent" status
    When Manager clicks "Take in work" in contact context menu
    Then Contact status changes to "Transferred to Agent" (green color)
    And Manager assumes responsibility for the contact
    Examples:
        | messenger |
        | Telegram  |
        | Viber     |
        | WhatsApp  |

@p2 @negative
Scenario Outline: Contact moves to No Response status after inactivity period
    Given Contact has "New" status in <messenger>
    When Contact does not respond for <inactivity_period> days
    Then Contact status automatically changes to "No Response" (red color)
    And Contact is considered inactive
    Examples:
        | messenger | inactivity_period |
        | Telegram  | 7                 |
        | Viber     | 7                 |
        | WhatsApp  | 7                 |

@p2 @negative
Scenario Outline: Contact marked as Not Valid during phone verification
    Given Contact has "UnAssigned" status
    When System verifies phone number for <messenger> availability
    And Phone number is invalid or incorrect
    Then Contact status changes to "Not Valid" (red color)
    And No message sending is possible
    Examples:
        | messenger |
        | Telegram  |
        | Viber     |
        | WhatsApp  |

@p2 @negative
Scenario Outline: Contact marked as Unreachable in messenger
    Given Contact has valid phone number for <messenger>
    When System detects contact is blocked or cannot receive messages
    Then Contact status changes to "Unreachable" (red color)
    And Messenger communication is impossible
    Examples:
        | messenger |
        | Telegram  |
        | Viber     |
        | WhatsApp  |

@p2 @negative
Scenario Outline: MD bot marks contact as No Potential after refusal
    Given Contact is in active conversation in <messenger>
    When Contact clearly refuses cooperation or shows no interest
    Then MD bot automatically changes status to "No Potential" (red color)
    And Contact is considered not interested
    Examples:
        | messenger |
        | Telegram  |
        | Viber     |
        | WhatsApp  |

@p3 @positive
Scenario Outline: Contact moves from No Potential to Med Priority in Slow Warm-up mode
    Given Contact has "No Potential" status in Slow Warm-up mode (gray color)
    When System sends periodic informational messages to contact in <messenger>
    And Contact responds to any message
    Then Contact status automatically changes to "Med Priority" (green color)
    And Contact returns to active warming process
    Examples:
        | messenger |
        | Telegram  |
        | Viber     |
        | WhatsApp  |

@p1 @positive
Scenario: Verify color coding in Contacts table
    Given Contacts page displays multiple contacts with different statuses
    Then Status badges show correct colors:
        | Status Category      | Statuses                           | Color  |
        | Initializing         | UnAssigned, Queue for 1st Message | Black  |
        | Good                 | New, Med Priority, High Priority, Ready for Agent, Transferred to Agent | Green |
        | Bad                  | No Response, Not Valid, Unreachable, No Potential | Red   |
        | Slow Warm-up         | No Potential (Slow Warm-up)       | Gray   |
    And Color consistency is maintained across the application

@p2 @positive
Scenario: Filter contacts by new status categories
    Given Contacts with all new status types exist
    When User applies status filters on Contacts page
    Then Filtering works correctly for all new statuses:
        | Status               | Filterable |
        | UnAssigned           | Yes        |
        | Queue for 1st Message| Yes        |
        | New                  | Yes        |
        | Med Priority         | Yes        |
        | High Priority        | Yes        |
        | Ready for Agent      | Yes        |
        | Transferred to Agent | Yes        |
        | No Response          | Yes        |
        | Not Valid            | Yes        |
        | Unreachable          | Yes        |
        | No Potential         | Yes        |

@p3 @positive
Scenario: Status transition logging and audit trail
    Given Contact undergoes multiple status changes
    When System processes status transitions
    Then Each transition is logged with:
        | Information          | Logged |
        | Previous status      | Yes    |
        | New status           | Yes    |
        | Transition reason    | Yes    |
        | Timestamp            | Yes    |
        | Trigger (system/MD bot/user) | Yes    |
    And Audit trail is available for reporting

@p2 @positive
Scenario: Bulk status operations with new status system
    Given Multiple contacts with "UnAssigned" status
    When Manager performs bulk operations
    Then System handles bulk status changes correctly
    And No data corruption occurs with new status values
    And Performance remains acceptable with large datasets