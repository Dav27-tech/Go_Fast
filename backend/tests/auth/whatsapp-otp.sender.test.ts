import { describe, expect, it } from "vitest";
import { WhatsAppOtpSender } from "../../src/modules/auth/whatsapp-otp.sender";

const config = {
  accessToken: "test-access-token",
  phoneNumberId: "123456789",
  graphApiVersion: "v27.0",
  templateName: "gofast_otp",
  templateLanguages: {
    fr: "fr",
    en: "en_US",
  },
};

describe("WhatsApp OTP sender", () => {
  it("sends a localized authentication template with the code in body and button", async () => {
    let capturedUrl = "";
    let capturedInit: RequestInit | undefined;
    const sender = new WhatsAppOtpSender(config, async (input, init) => {
      capturedUrl = String(input);
      capturedInit = init;
      return new Response(null, { status: 200 });
    });

    await sender.send("+243991234567", "123456", "en");

    expect(capturedUrl).toBe(
      "https://graph.facebook.com/v27.0/123456789/messages",
    );
    expect(capturedInit?.headers).toMatchObject({
      authorization: "Bearer test-access-token",
      "content-type": "application/json",
    });
    expect(JSON.parse(String(capturedInit?.body))).toMatchObject({
      messaging_product: "whatsapp",
      recipient_type: "individual",
      to: "243991234567",
      type: "template",
      template: {
        name: "gofast_otp",
        language: { code: "en_US" },
        components: [
          {
            type: "body",
            parameters: [{ type: "text", text: "123456" }],
          },
          {
            type: "button",
            sub_type: "url",
            index: "0",
            parameters: [{ type: "text", text: "123456" }],
          },
        ],
      },
    });
  });

  it("reports Meta rejections without including the access token", async () => {
    const sender = new WhatsAppOtpSender(
      config,
      async () => new Response(null, { status: 401 }),
    );

    await expect(
      sender.send("+243991234567", "123456", "fr"),
    ).rejects.toThrow("HTTP 401");
    await expect(
      sender.send("+243991234567", "123456", "fr"),
    ).rejects.not.toThrow(config.accessToken);
  });
});
