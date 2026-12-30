<%@ Page Title="Pre-Visit History" Language="C#" MasterPageFile="~/Controls/PortalMaster.master" AutoEventWireup="true"
    CodeBehind="PreVisitHistory.aspx.cs" Inherits="VetsCall.Web.Portal.PreVisitHistory" %>
<asp:Content ID="Main" ContentPlaceHolderID="PortalContent" runat="server">
    <div class="vc-card"><h2>Pre-Visit Symptom Form</h2><asp:Literal ID="litStatus" runat="server" />
    <asp:TextBox ID="txtSymptoms" runat="server" TextMode="MultiLine" Rows="4" CssClass="vc-input" style="width:100%;" placeholder="Describe symptoms, appetite, meds..." />
    <asp:Button ID="btnSubmit" runat="server" Text="Send to Vet" CssClass="btn-primary" OnClick="btnSubmit_Click" style="margin-top:8px;" /></div>
</asp:Content>