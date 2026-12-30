using System;
using System.Data;
using VetsCall.BAL;
using VetsCall.BAL.Models;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Clients
{
    public partial class QuickRegister : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "CLIENTS.QUICK.ADD";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ddlSpecies.DataSource = SqlHelper.ExecuteDataTable("SELECT SpeciesID, SpeciesName FROM dbo.MasterSpecies ORDER BY SpeciesName", CommandType.Text);
                ddlSpecies.DataTextField = "SpeciesName"; ddlSpecies.DataValueField = "SpeciesID"; ddlSpecies.DataBind();
            }
        }

        protected void btnSaveBook_Click(object sender, EventArgs e)
        {
            int clientId = new ClientService().SaveClient(new ClientDto
            {
                HomeClinicId = CurrentClinicId, FirstName = txtFirstName.Text.Trim(),
                LastName = txtLastName.Text.Trim(), PhonePrimary = txtPhone.Text.Trim(), Email = txtEmail.Text.Trim()
            });
            int patientId = new PatientService().SavePatient(new PatientDto
            {
                ClientId = clientId, HomeClinicId = CurrentClinicId, PatientName = txtPatientName.Text.Trim(),
                SpeciesId = Convert.ToInt32(ddlSpecies.SelectedValue), Gender = ddlGender.SelectedValue,
                WeightKg = decimal.TryParse(txtWeight.Text, out decimal w) ? w : 0m
            });
            Session["ActiveClientID"] = clientId;
            Session["ActivePatientID"] = patientId;
            Response.Redirect("~/Pages/Appointments/Scheduler.aspx");
        }
    }
}