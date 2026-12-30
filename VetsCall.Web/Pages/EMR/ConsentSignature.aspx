<%@ Page Title="Consent Signature" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ConsentSignature.aspx.cs" Inherits="VetsCall.Web.Pages.EMR.ConsentSignature" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Electronic Consent &amp; Signature</h2>
        <asp:Literal ID="litStatus" runat="server" />
        <asp:HiddenField ID="hfSignature" runat="server" />
        <canvas id="sigPad" width="520" height="160" style="border:1px solid #cbd5e1;background:#fff;border-radius:6px;"></canvas>
        <div style="margin-top:10px;"><asp:Button ID="btnSaveSig" runat="server" Text="Save Signed Consent" CssClass="btn-primary" OnClick="btnSaveSig_Click" /></div>
    </div>
</asp:Content>