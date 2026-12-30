<%@ Page Title="SMS Templates" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="SmsTemplates.aspx.cs" Inherits="VetsCall.Web.Pages.Admin.SmsTemplates" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>SMS &amp; WhatsApp Templates</h2>
    <asp:GridView ID="gvSms" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>