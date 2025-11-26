@JN @MenoraTrading @AddNativeLLMGatewayToInteractWithMD @ASK-9322
Feature: Add native LLM gateway to interact with MD
       As a system administrator
       I want to configure and use different LLM providers for messaging
       So that we can ensure reliable message delivery and have provider flexibility

@p1 @positive @smoke
Scenario Outline: Configure provider as default LLM provider
	Given User with Admin role is logged in
	When User navigates to General settings on Settings tab
	And Selects <llm_provider> as default LLM provider in LLM Provider Settings block
	And Saves the configuration
	Then System confirms "LLM provider settings saved successfully"
	And New conversations will use MetaDialog Proxy by default
Examples:
	| llm_provider     |
	| MetaDialog Proxy |
	| LLM Gateway      |

@p1 @positive
Scenario: Configure LLM Gateway as default LLM provider
	Given User with Admin role is logged in
	When User navigates to Settings > LLM Provider Settings
	And Selects "LLM Gateway" as default LLM provider
	And Saves the configuration
	Then System confirms "LLM provider settings saved successfully"
	And New conversations will use LLM Gateway by default

@p2 @positive
Scenario: Existing conversations maintain original LLM provider
	Given Contact has active conversation using MetaDialog Proxy
	When Admin changes default LLM provider to LLM Gateway
	Then Existing conversation continues using MetaDialog Proxy
	And Only new conversations use LLM Gateway
	And No disruption occurs in existing conversations

@p1 @positive
Scenario Outline: Mass sending delivers messages via MetaDialog Proxy
	Given Default LLM provider is set to "MetaDialog Proxy"
	And Contact with phone number "+380501234567" has status "Queue for 1st Message"
	When Mass sending campaign is executed for <messenger>
	Then System uses MetaDialog Proxy for message generation
	And Contact receives message in <messenger>
	And Contact status changes to "New"
	And Message delivery is confirmed
Examples:
	| messenger |
	| Telegram  |
	| Viber     |
	| WhatsApp  |

@p1 @positive
Scenario Outline: Mass sending delivers messages via LLM Gateway
	Given Default LLM provider is set to "LLM Gateway"
	And Contact with phone number "+380501234567" has status "Queue for 1st Message"
	When Mass sending campaign is executed for <messenger>
	Then System uses LLM Gateway for message generation
	And Contact receives message in <messenger>
	And Contact status changes to "New"
	And Message delivery is confirmed
Examples:
	| messenger |
	| Telegram  |
	| Viber     |
	| WhatsApp  |

@p2 @positive
Scenario: Compare message delivery performance between LLM providers
	Given Two identical mass sending campaigns:
	| Campaign | LLM Provider     | Contacts Count |
	| A        | MetaDialog Proxy |            100 |
	| B        | LLM Gateway      |            100 |
	When Both campaigns run simultaneously
	Then Both achieve similar delivery rates (>95%)
	And Both complete within acceptable time frame (<10% difference)
	And No significant performance degradation with either provider

@p3 @positive
Scenario: Message quality consistency across LLM providers
	Given Mass sending campaigns with both LLM providers
	When Analyzing message content and responses
	Then Both providers generate:
	| Quality Aspect           | Met by Both |
	| Grammatically correct    | Yes         |
	| Contextually appropriate | Yes         |
	| Brand voice consistent   | Yes         |
	| Response rate similar    | Yes         |

@p2 @negative
Scenario: Handle LLM provider unavailability during mass sending
	Given Default LLM provider is set to "MetaDialog Proxy"
	When MetaDialog Proxy service becomes unavailable
	And Mass sending campaign is in progress
	Then System implements fallback mechanism:
	| Action                       | Performed |
	| Retry primary provider       | Yes       |
	| Switch to secondary provider | Yes       |
	| Log outage details           | Yes       |
	| Notify administrator         | Yes       |
	And Campaign continues with minimal disruption

@p3 @positive
Scenario: LLM provider selection per campaign
	Given Multiple mass sending campaigns planned
	When Configuring individual campaigns
	Then Administrator can override default LLM provider per campaign
	And Campaign-specific setting doesn't affect global default
	And Both providers can be used simultaneously in different campaigns

@p2 @positive
Scenario: Monitor LLM provider performance metrics
	Given System uses both LLM providers
	When Viewing analytics dashboard
	Then Performance metrics are available per provider:
	| Metric                | Tracked |
	| Response time         | Yes     |
	| Delivery success rate | Yes     |
	| Error rate            | Yes     |
	| Cost per message      | Yes     |
	| User engagement       | Yes     |

@p3 @positive
Scenario: A/B testing between LLM providers
	Given Mass sending campaign to 1000 contacts
	When Configuring A/B test:
	| Group | LLM Provider     | Contacts |
	| A     | MetaDialog Proxy |      500 |
	| B     | LLM Gateway      |      500 |
	Then System splits contacts evenly between providers
	And Tracks performance metrics separately
	And Provides comparative analysis report

@p2 @negative
Scenario: Invalid LLM provider configuration
	Given Admin attempts to save invalid LLM configuration
	When Required provider fields are missing or invalid
	Then System displays appropriate validation errors
	And Prevents saving invalid configuration
	And Current working configuration remains unchanged

@p3 @positive
Scenario: Zero-downtime LLM provider switch
	Given System is actively processing messages
	When Admin changes default LLM provider
	Then New conversations immediately use new provider
	And Existing conversations continue with original provider
	And No message loss or duplication occurs
	And System maintains stability during transition