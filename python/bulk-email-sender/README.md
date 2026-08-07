# Bulk Email Sender

A Gmail-based simple Python utility for sending personalized HTML emails to multiple recipients listed in an Excel spreadsheet.

## Features

- Reads recipients from an Excel file
- Supports multiple email addresses per organization
- Validates email addresses before sending
- Sends HTML emails
- Supports file attachments
- Generates a success/failure report
- Configurable using environment variables

## Requirements

- Python 3.10+
- Gmail App Password

## Installation

```bash
git clone <repo>

cd bulk-email-sender

python -m venv venv

source venv/bin/activate
# or
venv\Scripts\activate

pip install -r requirements.txt
```

## Configuration

Copy

```bash
cp .env.example .env
```

Fill in:

```env
GMAIL_USER=
GMAIL_PASSWORD=

EXCEL_FILE=targets.xlsx
ATTACHMENT=document.pdf

EMAIL_SUBJECT=Your subject
```

## Usage

Place your Excel spreadsheet and attachment into the project directory.

Run

```bash
python send.py
```

## Excel format

The script expects:

| Column | Description |
| ------- | ----------- |
| A | Organization |
| C | Main email |
| E | International office email |

Multiple email addresses may be separated with commas.

## Notes

This project uses Gmail SMTP via yagmail.
It is recommended to use a Gmail App Password instead of your account password.
