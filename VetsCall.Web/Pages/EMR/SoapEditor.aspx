<%@ Page Title="SOAP Editor" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="SoapEditor.aspx.cs" Inherits="VetsCall.Web.Pages.EMR.SoapEditor" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>SOAP Clinical Entry</h2>
        <asp:Literal ID="litStatus" runat="server" />
        <asp:DropDownList ID="ddlSection" runat="server" CssClass="vc-select"><asp:ListItem Value="S">Subjective (Complaint/History)</asp:ListItem><asp:ListItem Value="O">Objective (Exam/Vitals)</asp:ListItem><asp:ListItem Value="A">Assessment (Diagnosis)</asp:ListItem><asp:ListItem Value="P">Treatment Plan</asp:ListItem></asp:DropDownList>
        <asp:TextBox ID="txtContent" runat="server" TextMode="MultiLine" Rows="5" CssClass="vc-input" style="width:100%;margin-top:8px;" />
        <div style="margin-top:10px;"><asp:Button ID="btnSave" runat="server" Text="Save SOAP Entry" CssClass="btn-primary" OnClick="btnSave_Click" /></div>
    </div>
</asp:Content>