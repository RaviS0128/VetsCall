<%@ Page Title="Add New Patient" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="PatientRegister.aspx.cs" Inherits="VetsCall.Web.Pages.Clients.PatientRegister" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Add New Patient</h2>
        <div class="vc-subtitle">Auto-creates the default &quot;Common Patient Medical Record&quot; POMR folder on save.</div>
        <asp:Literal ID="litStatus" runat="server" />
        <div class="vc-form-grid">
            <div class="vc-field vc-col-2"><label>Case Number(s) (comma-separated)</label><asp:TextBox ID="txtCases" runat="server" CssClass="vc-input font-mono" /></div>
            <div class="vc-field"><label>* Patient Name</label><asp:TextBox ID="txtName" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>Name (Other Language)</label><asp:TextBox ID="txtOtherLang" runat="server" CssClass="vc-input" /></div>

            <div class="vc-field"><label>Birth Date</label><asp:TextBox ID="txtDob" runat="server" TextMode="Date" CssClass="vc-input" /></div>
            <div class="vc-field"><label>OR Age (Years / Months)</label>
                <div style="display:flex;gap:6px;">
                    <asp:TextBox ID="txtAgeY" runat="server" CssClass="vc-input font-mono" placeholder="Y" />
                    <asp:TextBox ID="txtAgeM" runat="server" CssClass="vc-input font-mono" placeholder="M" />
                </div>
            </div>
            <div class="vc-field vc-col-2">
                <label>Weight &amp; Unit</label>
                <div style="display:flex;align-items:center;gap:10px;">
                    <asp:TextBox ID="txtWeight" runat="server" CssClass="vc-input font-mono" Width="110" />
                    <asp:RadioButtonList ID="rblUnit" runat="server" RepeatDirection="Horizontal">
                        <asp:ListItem Text="KG" Value="KG" Selected="True" />
                        <asp:ListItem Text="G" Value="G" />
                        <asp:ListItem Text="LB" Value="LB" />
                        <asp:ListItem Text="OZ" Value="OZ" />
                    </asp:RadioButtonList>
                </div>
            </div>

            <div class="vc-field"><label>* Species</label><asp:DropDownList ID="ddlSpecies" runat="server" CssClass="vc-select" AutoPostBack="true" OnSelectedIndexChanged="ddlSpecies_Changed" /></div>
            <div class="vc-field"><label>* Breed</label><asp:DropDownList ID="ddlBreed" runat="server" CssClass="vc-select" /></div>
            <div class="vc-field"><label>* Gender</label>
                <asp:DropDownList ID="ddlGender" runat="server" CssClass="vc-select">
                    <asp:ListItem Text="Male" /><asp:ListItem Text="Female" /><asp:ListItem Text="Neutered Male" /><asp:ListItem Text="Spayed Female" />
                </asp:DropDownList>
            </div>
            <div class="vc-field"><label>Patient Photo</label><asp:FileUpload ID="fuPhoto" runat="server" /></div>
        </div>
        <div style="margin-top:16px;text-align:right;">
            <asp:Button ID="btnSavePatient" runat="server" Text="Save Patient & Open EMR" CssClass="btn-primary" OnClick="btnSavePatient_Click" />
        </div>
    </div>
</asp:Content>