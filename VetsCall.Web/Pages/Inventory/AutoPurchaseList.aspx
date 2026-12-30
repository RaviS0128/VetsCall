<%@ Page Title="Auto Purchase List" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="AutoPurchaseList.aspx.cs" Inherits="VetsCall.Web.Pages.Inventory.AutoPurchaseList" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Automatic Purchase / Buy List (Below Threshold)</h2>
    <asp:GridView ID="gvBuy" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>