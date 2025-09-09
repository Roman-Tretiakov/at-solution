@JN @MenoraTrading @AnalyticsExportDeliveryReportByDateRange @MEN-433
Feature: Analytics: Export Delivery Report by Date Range
       As a marketing analyst
       I want to export delivery reports with date range filtering
       So that I can analyze campaign performance across different messengers

@p1 @positive @smoke
Scenario: Export delivery report with valid date range
	Given User is on Analytics page
	When User selects date range "start date" to "finish date"
	And Clicks "Download Report" button
	Then System generates Excel report
	And Report contains delivery data from "used start date" to "used finish date" period

@p1 @positive
Scenario: Report contains messenger-specific data sections
	Given User exports delivery report
	When Opening the Excel file
	Then Report contains separate sections for:
	| Messenger |
	| Telegram  |
	| Viber     |
	| WhatsApp  |
	And Each section shows statistics for that messenger only

@p2 @positive
Scenario: Report includes successful delivery statistics
	Given User exports delivery report
	When Examining the report
	Then Statistics are shown with breakdown:
	| Statistics type                      |
	| Premium accounts successful sending  |
	| Standart accounts successful sending |
	And Total successful deliveries calculated

@p2 @positive
Scenario: Report includes failed delivery statistics
	Given User exports delivery report
	When Examining the report
	Then Failed deliveries are shown with error details:
	| Information        | Included |
	| Total failed       | Yes      |
	| Error types        | Yes      |
	| Error counts       | Yes      |
	| Error descriptions | Yes      |

@p1 @positive
Scenario: Report includes total sent messages
	Given User exports delivery report
	When Examining the report
	Then Total sent messages count is displayed
	And Matches sum of successful + failed deliveries
	And Separate totals for each messenger

@p2 @positive
Scenario: Report includes responded contacts statistics
	Given User exports delivery report
	When Examining the report
	Then Responded contacts count is displayed
	And Percentage of responded contacts calculated
	And Breakdown by messenger available

@p3 @positive
Scenario: Date range filter validation
	Given User is on Analytics page
	When User selects invalid date range (e.g., "to" date before "from")
	Then "Download Report" button becomes disabled
	And System shows validation error "Invalid date range"

@p2 @negative
Scenario: Export report with no data available
	Given No delivery data exists for selected date range
	When User attempts to export report
	Then System generates report with zero values
	And All statistics show 0 or "No data"
	And File structure remains consistent

@p3 @positive
Scenario: Excel report format and structure
	Given User exports delivery report
	When Opening the Excel file
	Then File format is .xlsx
	And Contains multiple sheets if necessary
	And Includes headers:
	| Period              |
	| Messenger           |
	| Successful Premium  |
	| Successful Standard |
	| Failed              |
	| Error Types         |
	| Total Sent          |
	| Responded Contacts  |

@p2 @positive
Scenario: Large date range export performance
	Given User selects 6-month date range
	When Clicking "Download Report"
	Then System processes request within 30 seconds
	And Report generation completes successfully
	And File contains all relevant data without truncation

@p3 @positive
Scenario: Report includes timestamps and metadata
	Given User exports delivery report
	When Examining the report
	Then Includes generation timestamp
	And Date range in filename: "delivery_report_20240101_20240131.xlsx"
	And User information who generated the report

@p2 @negative
Scenario: Export without date selection
	Given User is on Analytics page
	When User clicks "Download Report" without selecting dates
	Then System shows error "Please select date range"
	And Report generation does not start

@p3 @positive
Scenario: Custom date range with time precision
	Given User needs specific time period analysis
	When Selecting date range with time component
	Then Report includes data with time precision
	And Filtering works at hourly/daily level

@p2 @positive
Scenario: Multi-messenger comparative statistics
	Given User exports delivery report
	When Analyzing the data
	Then Report allows comparison between messengers
	And Includes summary section with totals across all messengers
	And Shows performance metrics by platform