<%@ Page Title="Compliance Search Lists" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="SearchLists.aspx.cs" Inherits="VetsCall.Web.Pages.Compliance.SearchLists" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Client &amp; Patient Segmentation Lists</h2>
    <asp:GridView ID="gvList" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>