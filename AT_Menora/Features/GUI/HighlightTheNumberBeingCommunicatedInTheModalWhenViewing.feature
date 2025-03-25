@JN @MenoraTrading @Contacts @MEN-243
Feature: Phone Number Highlighting in Communication Modal
    As a user communicating with contacts
    I want to see which phone number is active in the conversation
    So that I can easily identify the current communication channel

@p1 @positive @smoke
Scenario: Verify number highlighting for active conversation
	Given User opens message history for contact with multiple phone numbers
	And Contact has status "Processing" with color #4CAF50
	When Communication is active on number "+380991234567"
	Then This number is highlighted with color #4CAF50
	And Highlight has 2px solid border
	And Other numbers appear without highlighting

@p1 @positive @smoke
Scenario: Highlight color matches contact status
	Given Contact status is "Ready for agent" with color #FFC107
	When Viewing communication modal
	And Active number is "+380991234567"
	Then Number highlight uses color #FFC107
	And Color contrast ratio meets WCAG AA standards

@p2 @positive
Scenario: Highlight updates when switching numbers
	Given Communication modal shows active number "+380991234567"
	When User switches to number "+380997654321"
	Then Previous number loses highlight
	And New number gets highlight matching current status color
	And Transition animation lasts 300ms maximum

@p2 @negative
Scenario: No highlight when no active communication
	Given Contact has no active conversations
	When Opening communication modal
	Then No phone numbers are highlighted
	And Placeholder shows "Select number to start communication"

@p3 @positive
Scenario: Highlight persists after modal actions
	Given Number "+380991234567" is highlighted
	When User performs:
	| action                       |
	| Sends new message            |
	| Receives message             |
	| Scrolls message history      |
	| Minimizes and restores modal |
	Then Highlight remains on original number
	And Color intensity remains consistent

@p3 @positive
Scenario Outline: Verify highlight in different statuses
	Given Contact has status "<status>"
	When Viewing active communication
	Then Number highlight uses "<color>"
	And Tooltip shows "<status>" on hover
Examples:
	| status          | color   |
	| Not Defined     | #9E9E9E |
	| Processing      | #4CAF50 |
	| Ready for agent | #FFC107 |
	| Took in work    | #2196F3 |
	| Failed          | #F44336 |

@p3 @positive
Scenario: Highlight visibility in different themes
	Given Application theme is set to:
	| theme         |
	| Light         |
	| Dark          |
	| High Contrast |
	When Viewing highlighted number
	Then Highlight remains clearly visible
	And Meets accessibility contrast requirements