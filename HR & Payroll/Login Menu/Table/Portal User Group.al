namespace Edupack.Basic;

using System.Security.AccessControl;
// *********************************************************************************************
//  Company Name  : EduPack Dynamics Pvt. Ltd.
//  Product       : Campus Dynamics ERP (Microsoft Business Central Add-on)
//  Developer     : Edupack Dynamics Team
//  Version       : Base
//  --------------------------------------------------------------------------------------------
//  Copyright © EduPack Dynamics Pvt. Ltd. All rights reserved.
//  Unauthorized reproduction or distribution of this code is prohibited.
//  For queries, contact: info@edupackdynamics.com; Mobile no : 9121866305
// *********************************************************************************************

table 33066389 "Portal User Group"
{
    // 
    // No   Date      Sign     Trigger                  Description
    // -----------------------------------------------------------------------------------------------
    // 01  19.10.09   GUNA    SID-ONVALIDATE         TO COPY LOGIN NAME

    Caption = 'Portal User Group';
    DataPerCompany = false;
    DrillDownPageId = "Portal User Group List";
    LookupPageId = "Portal User Group List";
    fields
    {
        field(1; "User Group Code"; Code[20])
        {
            Caption = 'User Group';
        }
        field(2; Description; Text[30])
        {
            Caption = 'Description';
        }

        field(5; "Block Group"; Boolean)
        {
            Description = 'SE-E423 10/05/12';
        }

    }

    keys
    {
        key(Key1; "User Group Code")
        {
            Clustered = true;
        }
    }



}

