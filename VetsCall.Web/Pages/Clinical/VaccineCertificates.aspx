<%@ Page Title="Vaccine Certificates" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="VaccineCertificates.aspx.cs" Inherits="VetsCall.Web.Pages.Clinical.VaccineCertificates" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Issued Vaccine, Rabies &amp; Health Certificates</h2>
    <asp:GridView ID="gvCerts" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>