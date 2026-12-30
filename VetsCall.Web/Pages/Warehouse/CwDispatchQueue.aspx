<%@ Page Title="CW Dispatch Queue" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="CwDispatchQueue.aspx.cs" Inherits="VetsCall.Web.Pages.Warehouse.CwDispatchQueue" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Central Warehouse Dispatch Queue</h2>
    <asp:GridView ID="gvDisp" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>