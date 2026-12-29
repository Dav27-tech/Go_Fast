import { env } from "../../config/env";

export interface WhatsAppOtpSenderConfig {
  accessToken: string;
  phoneNumberId: string;
  graphApiVersion: string;
  templateName: string;
  templateLanguages: Record<"fr" | "en", string>;
}

type FetchImplementation = typeof fetch;

export class WhatsAppOtpSender {
  constructor(
    private readonly config: WhatsAppOtpSenderConfig = {
      accessToken: env.WHATSAPP_ACCESS_TOKEN ?? "",
      phoneNumberId: env.WHATSAPP_PHONE_NUMBER_ID ?? "",
      graphApiVersion: env.WHATSAPP_GRAPH_API_VERSION,
      templateName: env.WHATSAPP_OTP_TEMPLATE_NAME ?? "",
      templateLanguages: {
        fr: env.WHATSAPP_OTP_TEMPLATE_LANGUAGE_FR,
        en: env.WHATSAPP_OTP_TEMPLATE_LANGUAGE_EN,
      },
    },
    private readonly fetchImplementation: FetchImplementation = fetch,
  ) {}

  async send(phone: string, code: string, language: "fr" | "en"): Promise<void> {
    const response = await this.fetchImplementation(
      `https://graph.facebook.com/${this.config.graphApiVersion}/${this.config.phoneNumberId}/messages`,
      {
        method: "POST",
        headers: {
          authorization: `Bearer ${this.config.accessToken}`,
          "content-type": "application/json",
        },
        body: JSON.stringify({
          messaging_product: "whatsapp",
          recipient_type: "individual",
          to: phone.replace(/^\+/, ""),
          type: "template",
          template: {
            name: this.config.templateName,
            language: { code: this.config.templateLanguages[language] },
            components: [
              {
                type: "body",
                parameters: [{ type: "text", text: code }],
              },
              {
                type: "button",
                sub_type: "url",
                index: "0",
                parameters: [{ type: "text", text: code }],
              },
            ],
          },
        }),
        signal: AbortSignal.timeout(10_000),
      },
    );

    if (!response.ok) {
      throw new Error(
        `WhatsApp Cloud API rejected the OTP request (HTTP ${response.status})`,
      );
    }
  }
}
