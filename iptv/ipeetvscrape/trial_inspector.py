from playwright.sync_api import sync_playwright

URL = "https://www.greatestiptv.com/try-iptv/?trial=true"

with sync_playwright() as p:
    browser = p.chromium.launch(headless=False)
    page = browser.new_page()

    print("Opening trial page...")

    page.goto(URL, wait_until="domcontentloaded")
    page.wait_for_timeout(5000)

    print("\nPAGE TITLE:")
    print(page.title())

    print("\nFORM DETAILS:")

    forms = page.locator("form")

    for i in range(forms.count()):
        form = forms.nth(i)

        print(f"\nForm {i + 1}")

        inputs = form.locator("input")

        for j in range(inputs.count()):
            field = inputs.nth(j)

            print({
                "name": field.get_attribute("name"),
                "type": field.get_attribute("type"),
                "placeholder": field.get_attribute("placeholder")
            })

        buttons = form.locator("button")

        for j in range(buttons.count()):
            button = buttons.nth(j)
            print("Button:", button.inner_text())

    print("\nInspection complete.")

    input("\nPress ENTER to close browser...")
    browser.close()