<%@ Page Title="Transfer Requests" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="TransferRequests.aspx.cs" Inherits="VetsCall.Web.Pages.Warehouse.TransferRequests" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Clinic Transfer Requests (TR)</h2>
    <asp:GridView ID="gvTr" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>