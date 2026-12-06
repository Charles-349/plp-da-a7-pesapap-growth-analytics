# PesaPap Growth Analytics

## Project Overview

This project analyses user growth, transaction activity, customer value and onboarding experiment performance for PesaPap, a Kenyan digital-payments startup.

The analysis uses Python, pandas, SQLite and SQL to generate business insights and support data-driven growth recommendations.

## Dataset

The project uses three generated datasets with a fixed random seed of 77.

| Dataset | Description | Primary Key |
|---|---|---|
| users | User registration details, signup dates, counties and acquisition channels | user_id |
| transactions | User transaction dates, products and transaction amounts | txn_id |
| experiment | User experiment group and conversion outcome | user_id |

### Table Relationships

- `users.user_id` identifies each registered user.
- `transactions.user_id` references `users.user_id`.
- `experiment.user_id` references `users.user_id`.

These are the logical primary-key and foreign-key relationships used in the analysis.

## Project Files

| File | Description |
|---|---|
| generate_data.py | Generates the three datasets |
| sql/queries.sql | Data validation and eight business SQL questions |
| pesapap_analysis.ipynb | Database creation, SQL analysis, KPIs, RFM, cohort retention and experiment analysis |
| reports/growth_memo.md | One-page business growth memo |
| requirements.txt | Python dependencies |
| .gitignore | Excludes generated CSV files, databases and temporary files |

## Tools and Technologies

- Python
- pandas
- NumPy
- SQLite
- SQL
- SciPy
- Google Colab
- GitHub

## How to Run the Project

1. Clone or download this repository.
2. Install the required dependencies:

   `pip install -r requirements.txt`

3. Run the data generator:

   `python generate_data.py`

4. Open `pesapap_analysis.ipynb` in Google Colab or Jupyter Notebook.
5. Run the notebook cells in order to create the SQLite database and execute the analysis.

The generated CSV files and SQLite database are excluded from Git tracking.

## Key Findings

- 3,000 registered users.
- 8,263 valid post-signup transactions.
- KES 10,956,778 in valid transaction value.
- KES 1,326.00 average transaction value.
- Send Money was the leading product by transaction value.
- Group B achieved a 13.81% conversion rate compared with 10.46% for Group A.
- Group B showed a 31.96% relative conversion lift, although the experiment allocation imbalance requires further investigation.

## Business Recommendation

Investigate the onboarding experiment's group allocation imbalance and conduct a balanced follow-up experiment. If the improvement is confirmed, consider adopting simplified signup. Also prioritise customer retention, reactivation and referral initiatives using the RFM customer segments.

## Data Limitations

Some transaction dates precede the associated users' signup dates. These records were retained in the raw database but excluded from valid post-signup activity analysis.

June 2026 transaction data is incomplete, ending on 13 June 2026. Partial and incomplete cohort periods are identified in the notebook.
