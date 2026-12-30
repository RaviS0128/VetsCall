<%@ Page Title="Formulary Master" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="FormularyMaster.aspx.cs" Inherits="VetsCall.Web.Pages.Clinical.FormularyMaster" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Formulary (ADP) Dosage Rules</h2>
    <asp:GridView ID="gvRules" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>