<%@ Page Title="Clinical Workflow Wizard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ClinicalWorkflowWizard.aspx.cs" Inherits="VetsCall.Web.Pages.Wizards.ClinicalWorkflowWizard" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>How-To Clinical Workflow Wizard</h2>
    <asp:Wizard ID="wizVisit" runat="server" OnFinishButtonClick="wizVisit_Finish">
        <WizardSteps>
            <asp:WizardStep Title="1. Complaint"><asp:TextBox ID="txtComp" runat="server" CssClass="vc-input" placeholder="Reason for visit" /></asp:WizardStep>
            <asp:WizardStep Title="2. Exam &amp; Assessment"><asp:TextBox ID="txtExam" runat="server" CssClass="vc-input" placeholder="Findings" /></asp:WizardStep>
            <asp:WizardStep Title="3. Plan &amp; Invoice"><asp:Label runat="server" Text="Ready to move to Plan Builder &amp; GST Checkout." /></asp:WizardStep>
        </WizardSteps>
    </asp:Wizard></div>
</asp:Content>