<%@ Page Title="Print Invoice" Language="C#" AutoEventWireup="true" CodeBehind="PrintInvoice.aspx.cs" Inherits="VetsCall.Web.Pages.Billing.PrintInvoice" %>
<!DOCTYPE html><html><head><meta charset="utf-8" /><title>Vets Call Invoice</title><link rel="stylesheet" href="/Content/vetscall.css" /></head>
<body style="padding:24px;"><h2>Vets Call — Tax Invoice</h2>
<asp:GridView ID="gvLines" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
<button onclick="window.print()" class="btn-primary" style="margin-top:12px;">Print</button></body></html>