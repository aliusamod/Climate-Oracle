Climate Oracle Smart Contract

Overview

The Climate Oracle Contract is a decentralized, crowdsourced climate data collection and validation system built on the Stacks blockchain using Clarity.
It allows users to submit real-world climate data — such as temperature, humidity, and location — which is then verified by other community members through a validation process.
Accurate submissions are rewarded with tokens to incentivize honest and reliable data reporting.

⚙️ Features
🧾 1. Data Submission

Users can submit climate data entries containing:

Location (up to 100 ASCII characters)

Temperature (between -50°C and 60°C)

Humidity (0% to 100%)

Each submission is automatically assigned a unique data-id and recorded with the sender’s address and timestamp.

Function:

(define-public (submit-climate-data (location (string-ascii 100)) (temperature int) (humidity uint)))

✅ 2. Community Validation

Other users (validators) can review and vote on the accuracy of submitted data.
A validation requires a 2/3 majority of votes (based on the current threshold) for the data to be marked as “validated.”
Validators cannot validate their own submissions.

Function:

(define-public (validate-data (data-id uint) (is-accurate bool)))

💰 3. Reward System

Submitters of data that pass validation are rewarded with tokens.
Rewards accumulate in their account balance, which can later be claimed.

Functions:

(define-private (reward-user (user principal)))
(define-public (claim-rewards))

🔧 4. Administrative Controls

Only the contract owner (deployer) can adjust system parameters such as:

Reward amount per accurate submission

Validation threshold (minimum votes required)

Functions:

(define-public (set-reward-amount (new-reward uint)))
(define-public (set-validation-threshold (new-threshold uint)))

📊 Read-Only Functions

You can query the following information without modifying the contract state:

Function	Description
(get-climate-data data-id)	Retrieve details of a specific climate data entry
(get-user-balance user)	Check token balance of a user
(get-user-submissions user)	List all submission IDs made by a user
(get-reward-amount)	View current reward setting
(get-validation-threshold)	View current validation threshold
(get-next-data-id)	Get the ID of the next expected data entry
🔐 Error Codes
Error Constant	Meaning
err-owner-only (err u100)	Function restricted to contract owner
err-invalid-data (err u101)	Invalid input data provided
err-insufficient-balance (err u102)	No rewards available to claim
err-data-not-found (err u103)	Requested data ID does not exist
err-already-validated (err u104)	User already voted on this data
📈 Data Structures

climate-data (map)
Stores submitted climate data records.

user-balances (map)
Tracks token balances for each user.

user-submissions (map)
Keeps a list of data IDs submitted by each user.

data-validators (map)
Records validators’ votes for specific data IDs.

🧠 Key Variables
Variable	Type	Description
next-data-id	uint	Counter for new data submissions
reward-per-accurate-submission	uint	Token reward for valid data
validation-threshold	uint	Minimum number of votes to finalize validation
🚀 Usage Example

Submit Data:

(contract-call? .climate-oracle submit-climate-data "Lagos" 30 80)


Validate Submission:

(contract-call? .climate-oracle validate-data u0 true)


Claim Rewards:

(contract-call? .climate-oracle claim-rewards)

🧾 License

This contract is open source and available under the MIT License.