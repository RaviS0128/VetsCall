<%@ Page Title="Annual Packages" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="AnnualPackages.aspx.cs" Inherits="VetsCall.Web.Pages.Billing.AnnualPackages" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Annual Wellness &amp; Membership Plans</h2>
    <asp:GridView ID="gvPlans" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>