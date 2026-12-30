<%@ Page Title="Inpatient Flow Sheet" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="InpatientFlowSheet.aspx.cs" Inherits="VetsCall.Web.Pages.Admissions.InpatientFlowSheet" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Inpatient Daily Flow Sheet</h2>
    <asp:GridView ID="gvSheet" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>