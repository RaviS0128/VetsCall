<%@ Page Title="Global Search" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="GlobalSearch.aspx.cs" Inherits="VetsCall.Web.Pages.Clients.GlobalSearch" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Global Client &amp; Patient Search</h2>
        <div style="display:flex;gap:8px;margin-bottom:14px;">
            <asp:TextBox ID="txtQuery" runat="server" CssClass="vc-input" placeholder="Search name, phone, microchip, case #, email..." />
            <asp:CheckBox ID="chkAllClinics" runat="server" Text="All Clinics" />
            <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn-primary" OnClick="btnSearch_Click" />
        </div>
        <asp:GridView ID="gvResults" runat="server" AutoGenerateColumns="false" CssClass="vc-table" DataKeyNames="ClientID,PatientID" OnRowCommand="gvResults_RowCommand">
            <Columns>
                <asp:BoundField DataField="ClientName" HeaderText="Owner" />
                <asp:BoundField DataField="PhonePrimary" HeaderText="Phone" />
                <asp:BoundField DataField="PatientName" HeaderText="Patient" />
                <asp:BoundField DataField="SpeciesName" HeaderText="Species" />
                <asp:BoundField DataField="BreedName" HeaderText="Breed" />
                <asp:BoundField DataField="CurrentBalance" HeaderText="Balance" DataFormatString="{0:N2}" ItemStyle-CssClass="num" />
                <asp:ButtonField Text="Pin to Dashboard" CommandName="PinPatient" />
            </Columns>
        </asp:GridView>
    </div>
</asp:Content>