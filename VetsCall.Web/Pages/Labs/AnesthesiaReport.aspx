<%@ Page Title="Anesthesia Report" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="AnesthesiaReport.aspx.cs" Inherits="VetsCall.Web.Pages.Labs.AnesthesiaReport" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Anesthesia Monitoring Log</h2>
    <asp:Literal ID="litStatus" runat="server" />
    <div class="vc-grid-4">
        <div><label>Protocol</label><asp:TextBox ID="txtProto" runat="server" CssClass="vc-input" /></div>
        <div><label>Pre-Med</label><asp:TextBox ID="txtPreMed" runat="server" CssClass="vc-input" /></div>
        <div><label>Induction</label><asp:TextBox ID="txtInd" runat="server" CssClass="vc-input" /></div>
        <div><label>Maintenance Gas</label><asp:TextBox ID="txtGas" runat="server" CssClass="vc-input" Text="Isoflurane" /></div>
    </div>
    <div style="margin-top:10px;"><asp:Button ID="btnSave" runat="server" Text="Save Anesthesia Log" CssClass="btn-primary" OnClick="btnSave_Click" /></div></div>
</asp:Content>