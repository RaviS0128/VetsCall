<%@ Page Title="Appointments" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="AppointmentView.aspx.cs" Inherits="VetsCall.Web.Pages.Appointments.AppointmentView" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Appointment View (10-min Intervals)</h2>
        <asp:GridView ID="gvAppts" runat="server" AutoGenerateColumns="false" DataKeyNames="AppointmentID" CssClass="vc-table" OnRowCommand="gvAppts_RowCommand">
            <Columns>
                <asp:BoundField DataField="StartDateTime" HeaderText="Time" DataFormatString="{0:HH:mm}" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="PatientName" HeaderText="Patient" />
                <asp:BoundField DataField="ClientName" HeaderText="Owner" />
                <asp:BoundField DataField="ReasonForVisit" HeaderText="Reason" />
                <asp:BoundField DataField="DoctorName" HeaderText="Doctor" />
                <asp:BoundField DataField="Status" HeaderText="Status" />
                <asp:ButtonField Text="Advance Status" CommandName="NextStatus" />
            </Columns>
        </asp:GridView>
    </div>
</asp:Content>