<%@ Page Title="Waiting List" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="WaitingList.aspx.cs" Inherits="VetsCall.Web.Pages.Appointments.WaitingList" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Patient Waiting List</h2>
        <asp:GridView ID="gvQueue" runat="server" AutoGenerateColumns="false" DataKeyNames="AppointmentID" CssClass="vc-table" OnRowCommand="gvQueue_RowCommand">
            <Columns>
                <asp:BoundField DataField="PatientName" HeaderText="Patient" />
                <asp:BoundField DataField="ClientName" HeaderText="Owner" />
                <asp:BoundField DataField="Status" HeaderText="Status" />
                <asp:BoundField DataField="WaitMinutes" HeaderText="Wait (m)" />
                <asp:ButtonField Text="Toggle Cart Ready" CommandName="ToggleCart" />
            </Columns>
        </asp:GridView>
    </div>
</asp:Content>