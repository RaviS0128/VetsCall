<%@ Page Title="Controlled Drug Log" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ControlledDrugLog.aspx.cs" Inherits="VetsCall.Web.Pages.Inventory.ControlledDrugLog" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Controlled / Narcotic Drug Register</h2>
    <asp:GridView ID="gvDrugs" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>