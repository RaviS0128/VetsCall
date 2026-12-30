<%@ Page Title="Shrink & Expiry" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ShrinkAndExpiry.aspx.cs" Inherits="VetsCall.Web.Pages.Inventory.ShrinkAndExpiry" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Shrink &amp; Expired Stock Log</h2>
    <asp:GridView ID="gvShrink" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>