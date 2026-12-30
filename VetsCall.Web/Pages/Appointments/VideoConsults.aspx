<%@ Page Title="Zoom Video Consultations" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="VideoConsults.aspx.cs" Inherits="VetsCall.Web.Pages.Appointments.VideoConsults" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Zoom Video Consultations</h2>
        <p class="vc-subtitle">Auto-generate Zoom meeting links using Server-to-Server OAuth and attach them to patient appointments.</p>
        <asp:Literal ID="litStatus" runat="server" />
        <div class="vc-grid-3" style="margin:14px 0;">
            <div class="vc-field">
                <label>Appointment</label>
                <asp:DropDownList ID="ddlAppt" runat="server" CssClass="vc-select" />
            </div>
            <div class="vc-field">
                <label>Meeting Topic</label>
                <asp:TextBox ID="txtTopic" runat="server" CssClass="vc-input" Text="Vets Call Tele-Consultation" />
            </div>
            <div class="vc-field">
                <label>Duration (Minutes)</label>
                <asp:TextBox ID="txtDuration" runat="server" CssClass="vc-input" Text="20" />
            </div>
        </div>
        <div style="display:flex;gap:10px;margin-bottom:16px;flex-wrap:wrap;">
            <asp:Button ID="btnCreateZoom" runat="server" Text="Generate Zoom Meeting Link" CssClass="btn-primary" OnClick="btnCreateZoom_Click" />
            <a href="/Pages/Comm/GatewaySettings.aspx" class="btn-outline">Zoom API Credentials</a>
        </div>
        <asp:GridView ID="gvSessions" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
    </div>
</asp:Content>