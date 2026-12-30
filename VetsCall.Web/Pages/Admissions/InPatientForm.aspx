<%@ Page Title="In-Patient Form (30-Min Grid)" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="InPatientForm.aspx.cs" Inherits="VetsCall.Web.Pages.Admissions.InPatientForm" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>In-Patient Form IPD — Click Yellow Cell to Mark Done (Green)</h2>
        <asp:UpdatePanel ID="upFlow" runat="server">
            <ContentTemplate>
                <asp:GridView ID="gvFlow" runat="server" AutoGenerateColumns="false" CssClass="vc-table" OnRowCommand="gvFlow_RowCommand">
                    <Columns>
                        <asp:BoundField DataField="FlowGroup" HeaderText="Group" />
                        <asp:BoundField DataField="TaskLabel" HeaderText="Activity / Rx" />
                        <asp:BoundField DataField="TimeSlot" HeaderText="Slot" ItemStyle-CssClass="font-mono" />
                        <asp:BoundField DataField="CellStatus" HeaderText="Status" />
                        <asp:TemplateField HeaderText="Toggle">
                            <ItemTemplate>
                                <asp:LinkButton runat="server" CommandName="ToggleCell" CommandArgument='<%# Eval("FlowEntryID") %>'
                                    CssClass='<%# Eval("CellStatus").ToString() == "DONE" ? "flow-btn flow-done" : "flow-btn flow-due" %>'>
                                    <%# Eval("CellStatus").ToString() == "DONE" ? "✓ Done" : "• Mark Done" %>
                                </asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</asp:Content>