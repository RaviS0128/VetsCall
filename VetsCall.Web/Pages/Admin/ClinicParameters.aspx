<%@ Page Title="Clinic Parameters" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ClinicParameters.aspx.cs" Inherits="VetsCall.Web.Pages.Admin.ClinicParameters" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>100+ Clinic Feature Parameters</h2>
    <asp:GridView ID="gvParams" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>