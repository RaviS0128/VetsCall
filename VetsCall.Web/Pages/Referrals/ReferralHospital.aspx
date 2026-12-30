<%@ Page Title="Referral Hospital" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ReferralHospital.aspx.cs" Inherits="VetsCall.Web.Pages.Referrals.ReferralHospital" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Referral Hospitals &amp; Email / Print EMR</h2>
        <asp:Literal ID="litStatus" runat="server" />
        <asp:GridView ID="gvDoctors" runat="server" AutoGenerateColumns="false" CssClass="vc-table">
            <Columns>
                <asp:BoundField DataField="DoctorName" HeaderText="Referring Doctor" />
                <asp:BoundField DataField="ClinicName" HeaderText="Referral Clinic" />
                <asp:BoundField DataField="Email" HeaderText="Email" />
                <asp:BoundField DataField="City" HeaderText="City" />
            </Columns>
        </asp:GridView>
        <div style="margin-top:14px;display:flex;gap:8px;">
            <asp:Button ID="btnEmailEmr" runat="server" Text="Email EMR Copy" CssClass="btn-primary" OnClick="btnEmailEmr_Click" />
            <asp:Button ID="btnExportXml" runat="server" Text="Export XML Summary" CssClass="btn-secondary" OnClick="btnExportXml_Click" />
        </div>
    </div>
</asp:Content>