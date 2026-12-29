import imaplib
import email
import getpass
from email.header import decode_header
from email.utils import parsedate_to_datetime

IMAP_SERVER = "imap.fastmail.com"
IMAP_PORT = 993

EMAIL_ADDRESS = "thomas@tdbnz.email"
FOLDER = "Automated IPTV Trial greattestiptv"

def decode_text(value):
    if not value:
        return ""

    parts = decode_header(value)
    result = ""

    for text, encoding in parts:
        if isinstance(text, bytes):
            result += text.decode(encoding or "utf-8", errors="replace")
        else:
            result += text

    return result


def main():
    password = getpass.getpass("Fastmail app password: ")

    try:
        mail = imaplib.IMAP4_SSL(IMAP_SERVER, IMAP_PORT)
        mail.login(EMAIL_ADDRESS, password)

        print("\nConnected to Fastmail.")

        status, _ = mail.select(f'"{FOLDER}"', readonly=True)

        if status != "OK":
            print("Could not open folder:", FOLDER)
            mail.logout()
            return

        status, data = mail.search(None, "ALL")

        if status != "OK":
            print("Could not search folder.")
            mail.logout()
            return

        message_ids = data[0].split()

        if not message_ids:
            print("No emails found in folder.")
            mail.logout()
            return

        latest_id = message_ids[-1]

        status, message_data = mail.fetch(
            latest_id,
            "(BODY.PEEK[HEADER])"
        )

        if status != "OK":
            print("Could not retrieve latest email.")
            mail.logout()
            return

        raw_email = message_data[0][1]
        msg = email.message_from_bytes(raw_email)

        subject = decode_text(msg.get("Subject"))
        sender = decode_text(msg.get("From"))
        date = msg.get("Date", "Unknown")

        print("\n========== LATEST EMAIL ==========")
        print("Folder:", FOLDER)
        print("Date:", date)
        print("From:", sender)
        print("Subject:", subject)
        print("==================================")

        mail.logout()

    except Exception as error:
        print("\nError:", error)


if __name__ == "__main__":
    main()