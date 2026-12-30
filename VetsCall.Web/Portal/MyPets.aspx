<%@ Page Title="My Pets" Language="C#" MasterPageFile="~/Controls/PortalMaster.master" AutoEventWireup="true"
    CodeBehind="MyPets.aspx.cs" Inherits="VetsCall.Web.Portal.MyPets" %>
<asp:Content ID="Main" ContentPlaceHolderID="PortalContent" runat="server">
    <div class="vc-card"><h2>My Registered Pets</h2><asp:GridView ID="gvPets" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>