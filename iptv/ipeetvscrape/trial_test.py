from playwright.sync_api import sync_playwright

URL = "https://www.greatestiptv.com/try-iptv/?trial=true"

email = input("Enter your email address: ").strip()

if not email or "@" not in email:
    print("Please enter a valid email address.")
    raise SystemExit(1)

with sync_playwright() as p:
    browser = p.chromium.launch(headless=False)
    page = browser.new_page()

    try:
        print("\nOpening trial page...")

        page.goto(URL, wait_until="domcontentloaded")
        page.wait_for_timeout(3000)

        print("Selecting Standard subscription...")

        page.get_by_role("button", name="Standard").click()

        print("Entering email address...")

        page.locator('input[name="email"]').fill(email)

        print("\nForm details:")
        print("Email:", email)
        print("Subscription: Standard")

        input("\nPress ENTER to submit the form...")

        print("\nSubmitting...")

        page.get_by_role(
            "button",
            name="ACTIVATE YOUR FREE TRIAL"
        ).click()

        page.wait_for_timeout(5000)

        print("\nSubmission response:")
        print("URL:", page.url)
        print("Title:", page.title())

        print("\nVisible page text:")
        print(page.locator("body").inner_text()[:3000])

        input("\nPress ENTER to close browser...")

    except Exception as error:
        print("\nError:", error)
        input("Press ENTER to close browser...")

    finally:
        browser.close()