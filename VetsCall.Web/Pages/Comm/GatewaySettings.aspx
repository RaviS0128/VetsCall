<%@ Page Title="Integration Gateways" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="GatewaySettings.aspx.cs" Inherits="VetsCall.Web.Pages.Comm.GatewaySettings" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Live Integration Gateways (SMTP, Twilio SMS, WhatsApp, Zoom &amp; Accounting)</h2>
        <p class="vc-subtitle">Credentials are stored per clinic in <code>dbo.ClinicParameters</code> (with <code>Web.config</code> fallback). Leave secret boxes blank to keep existing keys.</p>
        <asp:Literal ID="litStatus" runat="server" />

        <div class="vc-grid-3" style="margin-top:16px;">
            <div class="vc-field">
                <label>SMTP Host</label>
                <asp:TextBox ID="txtSmtpHost" runat="server" CssClass="vc-input" placeholder="smtp.gmail.com" />
            </div>
            <div class="vc-field">
                <label>SMTP Port</label>
                <asp:TextBox ID="txtSmtpPort" runat="server" CssClass="vc-input" Text="587" />
            </div>
            <div class="vc-field">
                <label>SMTP From Email</label>
                <asp:TextBox ID="txtSmtpFrom" runat="server" CssClass="vc-input" />
            </div>
            <div class="vc-field">
                <label>SMTP Username</label>
                <asp:TextBox ID="txtSmtpUser" runat="server" CssClass="vc-input" />
            </div>
            <div class="vc-field">
                <label>SMTP Password / App Key</label>
                <asp:TextBox ID="txtSmtpPass" runat="server" CssClass="vc-input" TextMode="Password" />
            </div>
            <div class="vc-field">
                <label>Enable SSL/TLS</label>
                <asp:CheckBox ID="chkSmtpSsl" runat="server" Checked="true" Text="Use TLS/SSL" />
            </div>
        </div>

        <hr style="margin:18px 0;" />
        <h3>Twilio SMS Gateway</h3>
        <div class="vc-grid-3">
            <div class="vc-field"><label>Twilio Account SID</label><asp:TextBox ID="txtTwilioSid" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>Twilio Auth Token</label><asp:TextBox ID="txtTwilioToken" runat="server" CssClass="vc-input" TextMode="Password" /></div>
            <div class="vc-field"><label>Twilio From Number (E.164)</label><asp:TextBox ID="txtTwilioFrom" runat="server" CssClass="vc-input" placeholder="+1..." /></div>
        </div>

        <hr style="margin:18px 0;" />
        <h3>Meta WhatsApp Business Cloud API</h3>
        <div class="vc-grid-2">
            <div class="vc-field"><label>WhatsApp Phone Number ID</label><asp:TextBox ID="txtWaPhoneId" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>WhatsApp Permanent Access Token</label><asp:TextBox ID="txtWaToken" runat="server" CssClass="vc-input" TextMode="Password" /></div>
        </div>

        <hr style="margin:18px 0;" />
        <h3>Zoom Video Consultation (Server-to-Server OAuth)</h3>
        <div class="vc-grid-3">
            <div class="vc-field"><label>Zoom Account ID</label><asp:TextBox ID="txtZoomAccountId" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>Zoom Client ID</label><asp:TextBox ID="txtZoomClientId" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>Zoom Client Secret</label><asp:TextBox ID="txtZoomSecret" runat="server" CssClass="vc-input" TextMode="Password" /></div>
        </div>

        <hr style="margin:18px 0;" />
        <h3>Accounting Sync (Tally Prime XML &amp; QuickBooks Online)</h3>
        <div class="vc-grid-3">
            <div class="vc-field"><label>Tally XML Server URL</label><asp:TextBox ID="txtTallyUrl" runat="server" CssClass="vc-input" Text="http://localhost:9000" /></div>
            <div class="vc-field"><label>QuickBooks Realm ID</label><asp:TextBox ID="txtQbRealmId" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>QuickBooks Bearer Access Token</label><asp:TextBox ID="txtQbToken" runat="server" CssClass="vc-input" TextMode="Password" /></div>
        </div>

        <div style="margin-top:18px;display:flex;gap:10px;align-items:center;flex-wrap:wrap;">
            <asp:Button ID="btnSave" runat="server" Text="Save All Gateway Settings" CssClass="btn-primary" OnClick="btnSave_Click" />
            <asp:DropDownList ID="ddlTestChannel" runat="server" CssClass="vc-select" Width="130">
                <asp:ListItem Text="EMAIL" Value="EMAIL" />
                <asp:ListItem Text="SMS" Value="SMS" />
                <asp:ListItem Text="WHATSAPP" Value="WHATSAPP" />
            </asp:DropDownList>
            <asp:TextBox ID="txtTestRecipient" runat="server" CssClass="vc-input" Width="220" placeholder="email or +9198..." />
            <asp:Button ID="btnSendTest" runat="server" Text="Send Live Test" CssClass="btn-outline" OnClick="btnSendTest_Click" />
        </div>
    </div>
</asp:Content>