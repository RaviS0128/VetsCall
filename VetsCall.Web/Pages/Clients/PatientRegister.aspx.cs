using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Clients
{
    public partial class PatientRegister : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "PATIENT.REGISTER.ADD";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ddlSpecies.DataSource = SqlHelper.ExecuteDataTable("SELECT SpeciesID, SpeciesName FROM dbo.MasterSpecies WHERE IsActive=1", CommandType.Text);
                ddlSpecies.DataTextField = "SpeciesName";
                ddlSpecies.DataValueField = "SpeciesID";
                ddlSpecies.DataBind();
                BindBreeds();
            }
        }

        protected void ddlSpecies_Changed(object sender, EventArgs e) => BindBreeds();

        private void BindBreeds()
        {
            if (string.IsNullOrEmpty(ddlSpecies.SelectedValue)) return;
            ddlBreed.DataSource = SqlHelper.ExecuteDataTable(
                "SELECT BreedID, BreedName FROM dbo.MasterBreeds WHERE SpeciesID=@S ORDER BY BreedName",
                CommandType.Text, new SqlParameter("@S", Convert.ToInt32(ddlSpecies.SelectedValue)));
            ddlBreed.DataTextField = "BreedName";
            ddlBreed.DataValueField = "BreedID";
            ddlBreed.DataBind();
        }

        protected void btnSavePatient_Click(object sender, EventArgs e)
        {
            int clientId = Convert.ToInt32(Session["ActiveClientID"] ?? 0);
            if (clientId == 0) { litStatus.Text = "<div class='vc-alert-err'>Please register or select a Client first.</div>"; return; }

            string photoPath = null;
            if (fuPhoto.HasFile)
            {
                string ext = Path.GetExtension(fuPhoto.FileName).ToLowerInvariant();
                if (ext == ".jpg" || ext == ".jpeg" || ext == ".png")
                {
                    string fileName = $"{Guid.NewGuid()}{ext}";
                    string folder = Server.MapPath("~/Uploads/Patients/");
                    Directory.CreateDirectory(folder);
                    fuPhoto.SaveAs(Path.Combine(folder, fileName));
                    photoPath = "~/Uploads/Patients/" + fileName;
                }
            }

            int newPatId = 0;
            SqlHelper.ExecuteInTransaction((conn, tx) =>
            {
                using (var cmd = new SqlCommand(@"
                    INSERT INTO dbo.Patients (ClientID, HomeClinicID, PatientCode, PatientName, PatientNameOtherLang,
                        SpeciesID, BreedID, Gender, DateOfBirth, AgeYears, AgeMonths, CurrentWeightKg, WeightUnit, PhotoPath)
                    OUTPUT INSERTED.PatientID
                    VALUES (@C, @Clinic, @Code, @Name, @Other, @Sp, @Br, @Gen, @Dob, @Ay, @Am, @Wt, @Unit, @Photo);", conn, tx))
                {
                    cmd.Parameters.AddWithValue("@C", clientId);
                    cmd.Parameters.AddWithValue("@Clinic", CurrentClinicId);
                    cmd.Parameters.AddWithValue("@Code", $"PT-{DateTime.UtcNow:yyyyMMdd}-{new Random().Next(100, 999)}");
                    cmd.Parameters.AddWithValue("@Name", txtName.Text.Trim());
                    cmd.Parameters.AddWithValue("@Other", txtOtherLang.Text.Trim());
                    cmd.Parameters.AddWithValue("@Sp", Convert.ToInt32(ddlSpecies.SelectedValue));
                    cmd.Parameters.AddWithValue("@Br", string.IsNullOrEmpty(ddlBreed.SelectedValue) ? (object)DBNull.Value : Convert.ToInt32(ddlBreed.SelectedValue));
                    cmd.Parameters.AddWithValue("@Gen", ddlGender.SelectedValue);
                    cmd.Parameters.AddWithValue("@Dob", string.IsNullOrEmpty(txtDob.Text) ? (object)DBNull.Value : DateTime.Parse(txtDob.Text));
                    cmd.Parameters.AddWithValue("@Ay", int.TryParse(txtAgeY.Text, out int ay) ? (object)ay : DBNull.Value);
                    cmd.Parameters.AddWithValue("@Am", int.TryParse(txtAgeM.Text, out int am) ? (object)am : DBNull.Value);
                    cmd.Parameters.AddWithValue("@Wt", decimal.TryParse(txtWeight.Text, out decimal wt) ? (object)wt : DBNull.Value);
                    cmd.Parameters.AddWithValue("@Unit", rblUnit.SelectedValue);
                    cmd.Parameters.AddWithValue("@Photo", (object)photoPath ?? DBNull.Value);
                    newPatId = Convert.ToInt32(cmd.ExecuteScalar());
                }

                // Multi Case Numbers
                foreach (var c in txtCases.Text.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries))
                    SqlHelper.ExecuteNonQuery("INSERT INTO dbo.PatientCaseNumbers (PatientID, CaseNumber) VALUES (@P, @Num)",
                        CommandType.Text, conn, tx, new SqlParameter("@P", newPatId), new SqlParameter("@Num", c.Trim()));

                // Auto-create default POMR folder
                SqlHelper.ExecuteNonQuery(@"
                    INSERT INTO dbo.MedicalRecords (PatientID, ClinicID, RecordName, IsDefaultRecord, CreatedBy)
                    VALUES (@P, @Clinic, 'Common Patient Medical Record', 1, @Uid);",
                    CommandType.Text, conn, tx, new SqlParameter("@P", newPatId), new SqlParameter("@Clinic", CurrentClinicId), new SqlParameter("@Uid", CurrentUserId));
            });

            Session["ActivePatientID"] = newPatId;
            litStatus.Text = $"<div class='vc-alert-ok'>Patient saved (#{newPatId}) with default POMR folder!</div>";
        }
    }
}