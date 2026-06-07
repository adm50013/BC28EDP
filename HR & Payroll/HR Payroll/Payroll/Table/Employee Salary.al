// table 33066361 "Employee Salary"
// {
//     DataClassification = CustomerContent;

//     fields
//     {
//         field(1; "Employee No."; Code[20])
//         {
//             TableRelation = Employee."No.";
//         }

//         field(2; "Effective Date"; Date)
//         {
//         }

//         field(3; "Structure Code"; Code[20])
//         {
//             TableRelation = "Salary Structure Header".Code;
//         }

//         field(4; "Amount"; Decimal)
//         {
//         }

//         field(5; "Active"; Boolean)
//         {
//             InitValue = true;
//         }
//         field(6; "Component Code"; Code[20])
//         {
//             TableRelation = "Salary Component".Code;
//         }
//     }

//     keys
//     {
//         key(PK; "Employee No.", "Effective Date") { Clustered = true; }
//     }
//     trigger OnInsert()
//     var
//         EmpSalary: Record "Employee Salary";
//     begin
//         // Prevent duplicate effective date
//         EmpSalary.Reset();
//         EmpSalary.SetRange("Employee No.", "Employee No.");
//         EmpSalary.SetRange("Effective Date", "Effective Date");

//         if EmpSalary.FindFirst() then
//             Error('Salary already exists for this date');
//     end;
// }