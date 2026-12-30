<%@ Page Title="My Invoices" Language="C#" MasterPageFile="~/Controls/PortalMaster.master" AutoEventWireup="true"
    CodeBehind="MyInvoices.aspx.cs" Inherits="VetsCall.Web.Portal.MyInvoices" %>
<asp:Content ID="Main" ContentPlaceHolderID="PortalContent" runat="server">
    <div class="vc-card"><h2>My Invoices &amp; Payments</h2><asp:GridView ID="gvInv" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>