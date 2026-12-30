<%@ Page Title="Operative Report" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="OperativeReport.aspx.cs" Inherits="VetsCall.Web.Pages.Labs.OperativeReport" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Surgical Operative Report</h2>
    <asp:Literal ID="litStatus" runat="server" />
    <div class="vc-grid-4">
        <div><label>Pre-Op Diagnosis</label><asp:TextBox ID="txtPre" runat="server" CssClass="vc-input" /></div>
        <div><label>Post-Op Diagnosis</label><asp:TextBox ID="txtPost" runat="server" CssClass="vc-input" /></div>
        <div><label>Assistants</label><asp:TextBox ID="txtAsst" runat="server" CssClass="vc-input" /></div>
    </div>
    <asp:TextBox ID="txtNotes" runat="server" TextMode="MultiLine" Rows="4" CssClass="vc-input" style="width:100%;margin-top:8px;" />
    <div style="margin-top:10px;"><asp:Button ID="btnSave" runat="server" Text="Save Operative Report" CssClass="btn-primary" OnClick="btnSave_Click" /></div></div>
</asp:Content>