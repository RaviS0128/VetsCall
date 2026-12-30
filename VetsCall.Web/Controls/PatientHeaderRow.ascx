<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="PatientHeaderRow.ascx.cs" Inherits="VetsCall.Web.Controls.PatientHeaderRow" %>
<div class="vc-banner-row" style="background:#f8fafc;">
    <div><strong><asp:Literal ID="litPatient" runat="server" /></strong> · <asp:Literal ID="litMeta" runat="server" /></div>
    <div><a href="/Pages/Referrals/ReferralHospital.aspx">Referral Info</a></div>
</div>