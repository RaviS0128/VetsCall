<%@ Page Title="Print Rx Label" Language="C#" AutoEventWireup="true" CodeBehind="PrintRxLabel.aspx.cs" Inherits="VetsCall.Web.Pages.EMR.PrintRxLabel" %>
<!DOCTYPE html><html><head><meta charset="utf-8" /><title>Rx Label</title><link rel="stylesheet" href="/Content/vetscall.css" /></head>
<body style="padding:16px;font-family:monospace;max-width:340px;">
    <strong>Vets Call Pharmacy — Rx Label</strong><hr />
    <div><asp:Literal ID="litLabel" runat="server" /></div>
    <button onclick="window.print()" class="btn-primary" style="margin-top:12px;">Print Label</button>
</body></html>