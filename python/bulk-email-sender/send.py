import os
import re
import time

import openpyxl
import yagmail
from dotenv import load_dotenv

load_dotenv()

# Configuration
EXCEL_FILE = os.getenv("EXCEL_FILE", "targets.xlsx")
ATTACHMENT = os.getenv("ATTACHMENT")

GMAIL_USER = os.getenv("GMAIL_USER")
GMAIL_PASSWORD = os.getenv("GMAIL_PASSWORD")

EMAIL_SUBJECT = os.getenv("EMAIL_SUBJECT", "")
EMAIL_BODY_HTML = os.getenv("EMAIL_BODY_HTML", "")

EMAIL_REGEX = re.compile(
    r"(^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+$)"
)


def load_workbook():
    if not os.path.exists(EXCEL_FILE):
        raise FileNotFoundError(f"Excel file not found: {EXCEL_FILE}")

    return openpyxl.load_workbook(EXCEL_FILE)


def collect_recipients(*emails):
    recipients = []

    for email_field in emails:
        if not email_field:
            continue

        for email in email_field.split(","):
            email = email.strip()

            if EMAIL_REGEX.match(email):
                recipients.append(email)

    return recipients


def send_emails():
    wb = load_workbook()
    sheet = wb.active

    yag = yagmail.SMTP(GMAIL_USER, GMAIL_PASSWORD)

    success = []
    failure = []

    for row in sheet.iter_rows(min_row=2, values_only=True):
        university = row[0]
        email_main = row[2]
        email_international = row[4]

        recipients = collect_recipients(
            email_main,
            email_international,
        )

        if not recipients:
            print(f"[SKIPPED] No valid email for {university}")
            failure.append(university)
            continue

        try:
            yag.send(
                to=recipients,
                subject=EMAIL_SUBJECT,
                contents=EMAIL_BODY_HTML,
                attachments=ATTACHMENT if ATTACHMENT else None,
            )

            print(f"[OK] {university}")
            success.append(university)

        except Exception as e:
            print(f"[ERROR] {university}: {e}")
            failure.append(university)

        time.sleep(3)

    print("\n========== SUMMARY ==========")

    print(f"\nSuccessful ({len(success)}):")
    for item in success:
        print(f" - {item}")

    print(f"\nFailed ({len(failure)}):")
    for item in failure:
        print(f" - {item}")


if __name__ == "__main__":
    send_emails()
