@JN @MenoraTrading @UIEdits @MEN-9307
Feature: UI edits for improved user experience
       As a system user
       I want enhanced visual indicators and improved text labels
       So that I can work more efficiently with better visual cues and clearer interface

@p1 @positive @smoke
Scenario Outline: Apply dark green color to "Ready for agent" and "Interested" statuses
	Given User is on Contacts page
	And There are contacts with <status_name>
	When Viewing contacts with different statuses
	Then Status badges for <status_name> are dark green (#006400)
	And Color is consistent across all instances
	And Color meets accessibility contrast requirements
Examples:
	| status_name     |
	| Ready for agent |
	| Interested      |

@p1 @positive
Scenario: Implement blinking effect for active statuses
	Given User is on Contacts page
	When Viewing contacts with statuses "Processing", "Ready for agent", or "Interested"
	Then These status badges have subtle blinking animation
	And Blinking effect draws attention without being distracting
	And Animation can be disabled in user preferences if needed

@p2 @positive
Scenario: Standardize status badge sizes
	Given User is on Contacts page
	When Viewing status badges for all contact statuses
	Then All status badges have uniform dimensions:
	| Property  | Value      |
	| Height    | Consistent |
	| Width     | Consistent |
	| Padding   | Consistent |
	| Font size | Consistent |
	And No visual size variations between different statuses

@p1 @positive
Scenario: Rename filter labels in Filters modal
	Given User opens Filters modal on Contacts page
	Then Filter labels contains next names
	| Label                 |
	| "Incoming lead?"      |
	| "Read last message?"  |
	| "Read first message?" |
	| "Has dialog?"         |
	| "Contact created"     |
	| "Contact Updated"     |
	And All renamed filters function correctly

@p2 @positive
Scenario: Remove "Last start conversation at" filter
	Given User opens Filters modal on Contacts page
	When Browsing available filters
	Then Filter "Last start conversation at" is completely removed
	And No functionality is broken by its removal
	And Remaining filters are properly spaced

@p1 @positive
Scenario: Capitalize page titles throughout application
	Given User navigates through different pages
	Then All page titles use proper capitalization:
	| Page      | Displayed As |
	| contacts  | "Contacts"   |
	| prices    | "Prices"     |
	| leads     | "Leads"      |
	| analytics | "Analytics"  |
	| settings  | "Settings"   |
	| testing   | "Testing"    |
	And Consistency is maintained across navigation

@p2 @positive
Scenario: Expand left scroll area on Sim-cards settings page
	Given User is on Sim-cards settings page
	When Viewing the left panel with SIM cards list
	Then Left scroll area spans full page height
	And No empty space below the list
	And Scroll functionality works smoothly
	And Responsive design is maintained

@p1 @positive
Scenario: Highlight flooded SIM cards with red color
	Given User is on Sim-cards settings page
	When Viewing SIM cards list
	Then Cards with "flood" status are highlighted in red
	And Red color is clearly distinguishable from other statuses
	And Visual indicator helps quickly identify problematic cards

@p3 @positive
Scenario: Maintain functionality after UI changes
	Given All UI edits have been implemented
	When User performs normal operations on affected pages
	Then All existing functionality remains intact:
	| Functionality       | Works Correctly |
	| Contact filtering   | Yes             |
	| Status updates      | Yes             |
	| SIM card management | Yes             |
	| Page navigation     | Yes             |
	And No regression issues are introduced

@p2 @positive
Scenario: Responsive design with new UI changes
	Given User accesses system from different devices
	When Viewing updated UI elements on:
	| Device Type | Screen Size |
	| Desktop     | 1920x1080   |
	| Laptop      | 1366x768    |
	| Tablet      | 768x1024    |
	| Mobile      | 375x667     |
	Then All UI edits display correctly and maintain functionality
	And No elements are broken or overlapping

@p3 @positive
Scenario: Accessibility compliance with color changes
	Given User with visual impairments uses the system
	When New color scheme and animations are applied
	Then All changes meet WCAG 2.1 AA compliance:
	| Requirement                | Met |
	| Color contrast ratio       | Yes |
	| No reliance on color alone | Yes |
	| Animation controls         | Yes |
	And Screen readers properly interpret new elements