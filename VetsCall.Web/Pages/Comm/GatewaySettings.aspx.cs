using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Comm
{
    public partial class GatewaySettings : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "COMM.GATEWAYS.CONFIG";
        private readonly MessagingGatewayService _svc = new MessagingGatewayService();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) LoadSettings();
        }

        private void LoadSettings()
        {
            txtSmtpHost.Text = _svc.GetSetting(CurrentClinicId, "SMTP.HOST", "Smtp:Host");
            txtSmtpPort.Text = _svc.GetSetting(CurrentClinicId, "SMTP.PORT", "Smtp:Port");
            txtSmtpFrom.Text = _svc.GetSetting(CurrentClinicId, "SMTP.FROM", "Smtp:FromEmail");
            txtSmtpUser.Text = _svc.GetSetting(CurrentClinicId, "SMTP.USER", "Smtp:Username");
            chkSmtpSsl.Checked = !string.Equals(_svc.GetSetting(CurrentClinicId, "SMTP.SSL", "Smtp:EnableSsl"), "false", StringComparison.OrdinalIgnoreCase);

            txtTwilioSid.Text = _svc.GetSetting(CurrentClinicId, "TWILIO.ACCOUNT_SID", "Twilio:AccountSid");
            txtTwilioFrom.Text = _svc.GetSetting(CurrentClinicId, "TWILIO.FROM_NUMBER", "Twilio:FromNumber");
            txtWaPhoneId.Text = _svc.GetSetting(CurrentClinicId, "WHATSAPP.PHONE_NUMBER_ID", "WhatsApp:PhoneNumberId");

            txtZoomAccountId.Text = _svc.GetSetting(CurrentClinicId, "ZOOM.ACCOUNT_ID", "Zoom:AccountId");
            txtZoomClientId.Text = _svc.GetSetting(CurrentClinicId, "ZOOM.CLIENT_ID", "Zoom:ClientId");

            string tally = _svc.GetSetting(CurrentClinicId, "TALLY.ENDPOINT_URL", "Tally:EndpointUrl");
            txtTallyUrl.Text = string.IsNullOrEmpty(tally) ? "http://localhost:9000" : tally;
            txtQbRealmId.Text = _svc.GetSetting(CurrentClinicId, "QB.REALM_ID", "QuickBooks:RealmId");
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            _svc.SaveSetting(CurrentClinicId, "SMTP.HOST", txtSmtpHost.Text.Trim(), "EmailSMS", "SMTP Host", CurrentUserId);
            _svc.SaveSetting(CurrentClinicId, "SMTP.PORT", txtSmtpPort.Text.Trim(), "EmailSMS", "SMTP Port", CurrentUserId);
            _svc.SaveSetting(CurrentClinicId, "SMTP.FROM", txtSmtpFrom.Text.Trim(), "EmailSMS", "SMTP From", CurrentUserId);
            _svc.SaveSetting(CurrentClinicId, "SMTP.USER", txtSmtpUser.Text.Trim(), "EmailSMS", "SMTP User", CurrentUserId);
            _svc.SaveSetting(CurrentClinicId, "SMTP.SSL", chkSmtpSsl.Checked ? "true" : "false", "EmailSMS", "SMTP SSL", CurrentUserId);
            if (!string.IsNullOrWhiteSpace(txtSmtpPass.Text))
                _svc.SaveSetting(CurrentClinicId, "SMTP.PASS", txtSmtpPass.Text.Trim(), "EmailSMS", "SMTP Password", CurrentUserId);

            _svc.SaveSetting(CurrentClinicId, "TWILIO.ACCOUNT_SID", txtTwilioSid.Text.Trim(), "EmailSMS", "Twilio SID", CurrentUserId);
            _svc.SaveSetting(CurrentClinicId, "TWILIO.FROM_NUMBER", txtTwilioFrom.Text.Trim(), "EmailSMS", "Twilio From", CurrentUserId);
            if (!string.IsNullOrWhiteSpace(txtTwilioToken.Text))
                _svc.SaveSetting(CurrentClinicId, "TWILIO.AUTH_TOKEN", txtTwilioToken.Text.Trim(), "EmailSMS", "Twilio Token", CurrentUserId);

            _svc.SaveSetting(CurrentClinicId, "WHATSAPP.PHONE_NUMBER_ID", txtWaPhoneId.Text.Trim(), "EmailSMS", "WhatsApp Phone ID", CurrentUserId);
            if (!string.IsNullOrWhiteSpace(txtWaToken.Text))
                _svc.SaveSetting(CurrentClinicId, "WHATSAPP.ACCESS_TOKEN", txtWaToken.Text.Trim(), "EmailSMS", "WhatsApp Token", CurrentUserId);

            _svc.SaveSetting(CurrentClinicId, "ZOOM.ACCOUNT_ID", txtZoomAccountId.Text.Trim(), "Video", "Zoom Account ID", CurrentUserId);
            _svc.SaveSetting(CurrentClinicId, "ZOOM.CLIENT_ID", txtZoomClientId.Text.Trim(), "Video", "Zoom Client ID", CurrentUserId);
            if (!string.IsNullOrWhiteSpace(txtZoomSecret.Text))
                _svc.SaveSetting(CurrentClinicId, "ZOOM.CLIENT_SECRET", txtZoomSecret.Text.Trim(), "Video", "Zoom Client Secret", CurrentUserId);

            _svc.SaveSetting(CurrentClinicId, "TALLY.ENDPOINT_URL", txtTallyUrl.Text.Trim(), "Accounting", "Tally XML URL", CurrentUserId);
            _svc.SaveSetting(CurrentClinicId, "QB.REALM_ID", txtQbRealmId.Text.Trim(), "Accounting", "QuickBooks Realm ID", CurrentUserId);
            if (!string.IsNullOrWhiteSpace(txtQbToken.Text))
                _svc.SaveSetting(CurrentClinicId, "QB.ACCESS_TOKEN", txtQbToken.Text.Trim(), "Accounting", "QuickBooks Access Token", CurrentUserId);

            litStatus.Text = "<div class='vc-alert-ok'>Gateway settings saved securely for this clinic.</div>";
        }

        protected void btnSendTest_Click(object sender, EventArgs e)
        {
            string recipient = txtTestRecipient.Text.Trim();
            if (string.IsNullOrEmpty(recipient))
            {
                litStatus.Text = "<div class='vc-alert-err'>Enter a test email or phone number first.</div>";
                return;
            }
            long logId = _svc.QueueMessage(CurrentClinicId, null, ddlTestChannel.SelectedValue,
                recipient, "Vets Call Live Gateway Test", "Hello! Your Vets Call messaging gateway is connected.", "GATEWAY_TEST", CurrentUserId);
            GatewaySendResult res = _svc.DispatchQueuedMessage(logId);
            string css = res.Success ? "vc-alert-ok" : "vc-alert-err";
            litStatus.Text = "<div class='" + css + "'>" + Server.HtmlEncode(res.ResponseMessage) + "</div>";
        }
    }
}