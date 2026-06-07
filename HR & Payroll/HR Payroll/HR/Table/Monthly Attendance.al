// table 33066386 "Monthly Attendance"
// {
//     DataClassification = ToBeClassified;

//     fields
//     {
//         field(1; No; code[20])
//         {
//             DataClassification = ToBeClassified;
//             Editable = false;
//         }
//         field(2; "Attendance Cycle Code"; Code[20])
//         {
//             TableRelation = "Payroll Salary Cycle";
//             trigger OnValidate()
//             var
//                 PayrollSalaryCycleRec: Record "Payroll Salary Cycle";
//             begin
//                 if PayrollSalaryCycleRec.Get("Attendance Cycle Code") then begin
//                     "Att Start Date" := PayrollSalaryCycleRec."Start Date";
//                     "Att End Date" := PayrollSalaryCycleRec."End Date";
//                     Month := PayrollSalaryCycleRec."Month No.";
//                     Year := PayrollSalaryCycleRec.Year;
//                 end;
//             end;
//         }
//         field(3; "Att Start Date"; Date)
//         {
//             Editable = false;
//         }
//         field(4; "Att End Date"; Date)
//         {
//             Editable = false;
//         }
//         field(5; Month; Integer)
//         {
//             Editable = false;
//         }
//         field(6; Year; Integer)
//         {
//             Editable = false;
//         }
//         field(7; "Posting Date"; Date)
//         {
//             Editable = false;
//         }
//     }

//     keys
//     {
//         key(Key1; No)
//         {
//             Clustered = true;
//         }
//     }

//     fieldgroups
//     {
//         // Add changes to field groups here
//     }

//     var
//         myInt: Integer;

//     trigger OnInsert()
//     var
//         NoSeriesMgt: Codeunit "No. Series";
//         PayrollSetup: Record "HRPayroll Setup";
//     begin
//         "Posting Date" := WorkDate();
//         if No = '' then begin
//             PayrollSetup.Get();
//             PayrollSetup.TestField("Att No Series");
//             No := NoSeriesMgt.GetNextNo(PayrollSetup."Att No Series", WorkDate());
//         end;
//     end;

//     trigger OnModify()
//     begin

//     end;

//     trigger OnDelete()
//     begin

//     end;

//     trigger OnRename()
//     begin

//     end;

// }