<%@ Page Title="GST Settings" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="GstSettings.aspx.cs" Inherits="VetsCall.Web.Pages.Billing.GstSettings" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>GST Tax Slabs &amp; Reverse-Tax Configuration</h2>
    <asp:GridView ID="gvTax" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>