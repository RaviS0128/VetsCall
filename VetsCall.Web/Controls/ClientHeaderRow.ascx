<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="ClientHeaderRow.ascx.cs" Inherits="VetsCall.Web.Controls.ClientHeaderRow" %>
<div class="vc-banner-row">
    <div><strong><asp:Literal ID="litName" runat="server" /></strong> · <asp:Literal ID="litContact" runat="server" /></div>
    <div class="font-mono">Accounting: ₹<asp:Literal ID="litBalance" runat="server" Text="0.00" /></div>
</div>