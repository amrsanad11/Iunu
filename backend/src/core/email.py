from sendgrid import SendGridAPIClient
from sendgrid.helpers.mail import Mail
from core.config import SENDGRID_API_KEY, MAIL_FROM, MAIL_FROM_NAME

def send_email(to: str, subject: str, html_content: str) -> bool:
    message = Mail(
        from_email=(MAIL_FROM, MAIL_FROM_NAME),
        to_emails=to,
        subject=subject,
        html_content=html_content
    )
    try:
        sg = SendGridAPIClient(SENDGRID_API_KEY)
        sg.send(message)
        return True
    except Exception as e:
        print("SendGrid Email Error:", e)
        return False
