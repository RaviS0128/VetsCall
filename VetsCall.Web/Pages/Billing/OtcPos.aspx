<%@ Page Title="OTC POS" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="OtcPos.aspx.cs" Inherits="VetsCall.Web.Pages.Billing.OtcPos" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Over-The-Counter (OTC) Pharmacy &amp; Pet Shop POS</h2>
    <asp:Literal ID="litStatus" runat="server" />
    <div style="display:flex;gap:8px;">
        <asp:DropDownList ID="ddlGoods" runat="server" CssClass="vc-select" Width="320" />
        <asp:TextBox ID="txtQty" runat="server" Text="1" CssClass="vc-input" Width="80" />
        <asp:Button ID="btnSell" runat="server" Text="Dispense FIFO &amp; Bill" CssClass="btn-primary" OnClick="btnSell_Click" />
    </div></div>
</asp:Content>