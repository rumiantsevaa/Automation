from __future__ import annotations

import logging
import os
import re
import sys
import time
from pathlib import Path
from typing import Iterable

import openpyxl
import yagmail
from dotenv import load_dotenv

# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------

load_dotenv()

EXCEL_FILE = Path(os.getenv("EXCEL_FILE", "targets.xlsx"))
ATTACHMENT = os.getenv("ATTACHMENT")

GMAIL_USER = os.getenv("GMAIL_USER")
GMAIL_PASSWORD = os.getenv("GMAIL_PASSWORD")

EMAIL_SUBJECT = os.getenv("EMAIL_SUBJECT", "")
EMAIL_BODY_HTML = os.getenv("EMAIL_BODY_HTML", "")

SEND_DELAY_SECONDS = 3

EMAIL_REGEX = re.compile(
    r"(^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+$)"
)

# -----------------------------------------------------------------------------
# Logging
# -----------------------------------------------------------------------------

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)-8s | %(message)s",
    datefmt="%H:%M:%S",
)

logger = logging.getLogger(__name__)

# -----------------------------------------------------------------------------
# Helpers
# -----------------------------------------------------------------------------


def validate_environment() -> None:
    """Ensure all required environment variables are present."""

    required = {
        "GMAIL_USER": GMAIL_USER,
        "GMAIL_PASSWORD": GMAIL_PASSWORD,
    }

    missing = [name for name, value in required.items() if not value]

    if missing:
        raise RuntimeError(
            "Missing required environment variables:\n"
            + "\n".join(f" - {item}" for item in missing)
        )


def load_workbook() -> openpyxl.Workbook:
    """Load the Excel workbook."""

    if not EXCEL_FILE.exists():
        raise FileNotFoundError(
            f'Excel file "{EXCEL_FILE}" was not found.'
        )

    logger.info("Loading workbook: %s", EXCEL_FILE)

    return openpyxl.load_workbook(EXCEL_FILE)


def extract_recipients(*columns: str | None) -> list[str]:
    """
    Extract and validate recipient email addresses.

    Multiple emails can be separated by commas.
    """

    recipients: list[str] = []

    for column in columns:
        if not column:
            continue

        for email in column.split(","):
            email = email.strip()

            if EMAIL_REGEX.fullmatch(email):
                recipients.append(email)

    # Remove duplicates while preserving order
    return list(dict.fromkeys(recipients))


def send_email(
    client: yagmail.SMTP,
    recipients: Iterable[str],
) -> None:
    """Send a single email."""

    client.send(
        to=list(recipients),
        subject=EMAIL_SUBJECT,
        contents=EMAIL_BODY_HTML,
        attachments=ATTACHMENT if ATTACHMENT else None,
    )


# -----------------------------------------------------------------------------
# Main logic
# -----------------------------------------------------------------------------


def main() -> int:
    """Application entry point."""

    validate_environment()

    workbook = load_workbook()
    sheet = workbook.active

    logger.info("Connecting to Gmail...")

    client = yagmail.SMTP(GMAIL_USER, GMAIL_PASSWORD)

    successful: list[str] = []
    failed: list[str] = []

    logger.info("Starting email delivery...")

    for row in sheet.iter_rows(min_row=2, values_only=True):

        organization = row[0] or "Unknown"

        recipients = extract_recipients(
            row[2],
            row[4],
        )

        if not recipients:
            logger.warning(
                "[SKIPPED] %s - no valid email addresses",
                organization,
            )
            failed.append(organization)
            continue

        logger.info(
            "[SEND] %s -> %s",
            organization,
            ", ".join(recipients),
        )

        try:
            send_email(client, recipients)

            successful.append(organization)

            logger.info("[OK] %s", organization)

        except Exception as exc:
            failed.append(organization)

            logger.exception(
                "[FAILED] %s (%s)",
                organization,
                exc,
            )

        time.sleep(SEND_DELAY_SECONDS)

    logger.info("")
    logger.info("=" * 60)
    logger.info("Delivery finished")
    logger.info("=" * 60)

    logger.info("Successful: %d", len(successful))
    logger.info("Failed: %d", len(failed))

    if successful:
        logger.info("\nSuccessful organizations:")
        for item in successful:
            logger.info("  ✓ %s", item)

    if failed:
        logger.info("\nFailed organizations:")
        for item in failed:
            logger.info("  ✗ %s", item)

    return 0


# -----------------------------------------------------------------------------

if __name__ == "__main__":
    try:
        sys.exit(main())

    except KeyboardInterrupt:
        logger.warning("Interrupted by user.")
        sys.exit(130)

    except Exception as exc:
        logger.exception("Fatal error: %s", exc)
        sys.exit(1)