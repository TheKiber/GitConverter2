
#Region FormEventHandlers  

&AtServer
Procedure OnCreateAtServer(Cancel, StandardProcessing)	
	EventFormSetting(Parameters.ViewEvent);	
EndProcedure

#EndRegion

#Region FormHeaderItemsEventHandlers 

&AtClient
Procedure MetadataListOpen(Item, StandardProcessing)
	
	StandardProcessing = False;
	ShowValue(Undefined, MetaDataList);
	
EndProcedure

&AtClient
Procedure SessionDataOpen(Item, StandardProcessing)
	
	StandardProcessing = False;
	ShowValue(Undefined, SessionDataList);
	
EndProcedure

#EndRegion

#Region FormCommandsEventHandlers

&AtClient
Procedure NextEvent(Command)
	
	Var EventStructure;
	
	EventStructure = ThisForm.FormOwner.GetEventByID(CurrentID+1);
	EventFormSetting(EventStructure);
	
EndProcedure

&AtClient
Procedure PreviousEvent(Command)
	
	Var EventStructure;
	
	EventStructure = ThisForm.FormOwner.GetEventByID(CurrentID-1);
	EventFormSetting(EventStructure);
	
EndProcedure

#EndRegion

#Region Private

&AtServer
Procedure EventFormSetting(EventStructure)
	
	MetaDataList.Clear();
	SessionDataList.Clear();
	SpecialData.Clear();
	AccessData.Clear();  
	
	FilledPropsNamesInString = "CurrentID,EventsCount,DateTime,User,Application,Computer,EventPresentation,Comment,Metadata,Data,
	                           |DataPresentation,TransactionID,TransactionCompleteStatus,Session,ServerName,Port,SyncPort,
							   |TempStorageAddr";
	FillPropertyValues(ThisObject, EventStructure, FilledPropsNamesInString);
	Processing = FormAttributeToValue("Object");
	
	EventNames = Processing.GetSpecialEventsName();
	Items.DataViewPages.PagesRepresentation = FormPagesRepresentation.None;
	If Not EventStructure.IsSessionData Then
		Items.SessionDataSeparation.Visible = False;
	EndIf;
	If IsBlankString(TempStorageAddr) Then
		Items.DataViewPages.CurrentPage = Items.Simple;
		Items.Metadata.OpenButton = False;
		MetaDataList.Add(EventStructure.Metadata);
		SessionDataSeparation = "";
		SessionDataList.Clear();
	Else
		ExtraData = GetFromTempStorage(TempStorageAddr);
		If ExtraData.Property("SessionDataSeparationPresentation") Then
			// prepare session data oreview
			ArraySize = ExtraData.SessionDataSeparationPresentation.Count();
			For i=0 To ArraySize-1 Do
				SessionDataList.Add(ExtraData.SessionDataSeparationPresentation[i]);
			EndDo;
			SessionDataSeparation = Processing.ConvertArrayToString(ExtraData.SessionDataSeparationPresentation);
		EndIf;
		If ExtraData = Undefined OR TypeOf(ExtraData) <> Type("Structure") Then
			Items.DataViewPages.CurrentPage = Items.Simple;
			Return;
		EndIf;
		If NOT ExtraData.Property("Data") Then
			Items.DataViewPages.CurrentPage = Items.Simple;
			Return;
		EndIf;
		Structure = ExtraData.Data;
		TrueEvent = EventStructure.Event;
		If ExtraData.Property("Metadata") Then
			// здесь будет список метаданных (даже если из 1 элемента)
			ArraySize = ExtraData.Metadata.Count();
			For i=0 To ArraySize-1 Do
				If IsBlankString(ExtraData.Metadata[i]) Then
					Continue;
				EndIf;
				MetaDataList.Add(ExtraData.Metadata[i], ExtraData.MetadataPresentation[i]);
			EndDo;
			Metadata = Processing.ConvertArrayToString(ExtraData.MetadataPresentation);
		EndIf;
		If MetaDataList.Count() <= 1 Then
			Items.Metadata.OpenButton = False;
			Items.MetadataUser.OpenButton = False;
			Items.MetadataAccess.OpenButton = False;
			Items.MetadataAccessDenied.OpenButton = False;
		EndIf;
		// user operations, auth operations, configuration extension, user password policies
		If TrueEvent = EventNames[0] OR TrueEvent = EventNames[1] OR
			TrueEvent = EventNames[26] OR
			TrueEvent = EventNames[4] OR
			TrueEvent = EventNames[5] OR TrueEvent = EventNames[6] OR
			TrueEvent = EventNames[16] OR
			TrueEvent = EventNames[17] OR TrueEvent = EventNames[18] OR
			TrueEvent = EventNames[25] OR
			TrueEvent = EventNames[27] OR TrueEvent = EventNames[28] OR
			TrueEvent = EventNames[29] OR
			TrueEvent = EventNames[34] OR TrueEvent = EventNames[35] OR
			TrueEvent = EventNames[36] OR
			TrueEvent = EventNames[30] OR TrueEvent = EventNames[31] OR
			TrueEvent = EventNames[39] OR TrueEvent = EventNames[40] OR
			TrueEvent = EventNames[44] OR TrueEvent = EventNames[45] OR
			TrueEvent = EventNames[46] OR TrueEvent = EventNames[47] OR
			TrueEvent = EventNames[48] OR TrueEvent = EventNames[49] OR
			TrueEvent = EventNames[50] OR TrueEvent = EventNames[52] OR
			TrueEvent = EventNames[53] OR TrueEvent = EventNames[54]  OR
			TrueEvent = EventNames[55] OR TrueEvent = EventNames[56] OR
			TrueEvent = EventNames[57] OR TrueEvent = EventNames[58]
			Then
			For Each Item In Structure Do
				DataLine = SpecialData.Add();
				DataLine.ItemName = Processing.GetKeyPresentation(Item.Key);
				If TypeOf(Item.Value) = Type("Array") Then
					If TrueEvent = EventNames[4] OR TrueEvent = EventNames[5] OR TrueEvent = EventNames[6] Then
						If Item.Key = "SecondAuthenticationFactorSettings" OR Item.Key = "НастройкиВторогоФактораАутентификации" Then
							DataLine.ItemValue = Processing.ConvertArrayToString(Item.Value);
						Else 
							If Item.Key = "UserMatchingKeys" OR Item.Key = "КлючиСопоставленияПользователя" Then
								DataLine.ItemValue = Processing.ConvertArrayToString(Item.Value);	
							Else
								DataLine.ItemValue = Processing.GetRolePresentation(Item.Value);
							EndIf
						EndIf;
					Else
						DataLine.ItemValue = Processing.ConvertArrayToString(Item.Value);
					EndIf;
				Else
					LowKey = Lower(Item.Key);
					If LowKey = "defaultinterface" Then
						DataLine.ItemValue = Processing.GetPresentationFromFullName("Interfaces", Item.Value);
					ElsIf LowKey = "language" Then
						DataLine.ItemValue = Processing.GetPresentationFromFullName("Languages", Item.Value);
					ElsIf LowKey = "runmode" Then
						DataLine.ItemValue = String(ClientRunMode[Item.Value]);
					ElsIf LowKey = "secondauthenticationfactorsettingsprocessingtype" Then
						DataLine.ItemValue = String(SecondAuthenticationFactorSettingsProcessingType[Item.Value]);
					Else
						DataLine.ItemValue = String(Item.Value);
					EndIf;
				EndIf;
			EndDo;
			SpecialData.Sort("ItemName ASC");
			Items.DataViewPages.CurrentPage = Items.Auth_User;
			
		ElsIf IsATrueEvenWithSimpleSpecialDataFilling(TrueEvent) Then  
			
			FillSpecialDataFromStructure(Structure, Processing);
						
			Items.DataViewPages.CurrentPage = Items.AccessDenied;
			
			// Access ans some predefined data
		ElsIf TrueEvent = EventNames[11] Then
			CreateDataGrid(Items.AccessData1, ?(Structure.Property("Data") AND Structure.Data <> Undefined, Structure.Data, Undefined), True);
			Items.DataViewPages.CurrentPage = Items.Access;
		ElsIf TrueEvent = EventNames[2] OR TrueEvent = EventNames[3] Then
			// applied event mode
			If ExtraData.Data.Property("Right") Then
				DataLine = SpecialData.Add();
				DataLine.ItemName = Processing.GetKeyPresentation("Right");
				DataLine.ItemValue = RightPresentation(ExtraData.Data.Right);
				If ExtraData.Data.Property("AccessObject") Then
					DataLine = SpecialData.Add();
					DataLine.ItemName = Processing.GetKeyPresentation("AccessObject");
					DataLine.ItemValue = Processing.GetAccessControlObjectPresentation(ExtraData.Data.AccessObject);
				EndIf;
				If ExtraData.Data.Property("Action") Then
					DataLine = SpecialData.Add();
					DataLine.ItemName = Processing.GetKeyPresentation("Action");
					DataLine.ItemValue = Processing.GetActionPresentation(ExtraData.Data.Action);
				EndIf;
				Items.AccessData2.Visible = False;
			Else 
				If ExtraData.Data.Property("Action") Then
					DataLine = SpecialData.Add();
					DataLine.ItemName = Processing.GetKeyPresentation("Action");
					DataLine.ItemValue = Processing.GetActionPresentation(ExtraData.Data.Action);
					CreateDataGrid(Items.AccessData2, ?(Structure.Property("Data") AND Structure.Data <> Undefined, Structure.Data, Undefined));
					Items.AccessData2.Visible = True;
				EndIf;
			EndIf;
			Items.DataViewPages.CurrentPage = Items.AccessDenied;
		ElsIf TrueEvent = EventNames[41] OR TrueEvent = EventNames[42] OR TrueEvent = EventNames[43] OR TrueEvent = EventNames[51] Then
			// applied event mode
			If ExtraData.Data.Property("DebugServerUser") Then
				DataLine = SpecialData.Add();
				DataLine.ItemName = Processing.GetKeyPresentation("DebugServerUser");
				DataLine.ItemValue = ExtraData.Data.DebugServerUser;
			EndIf;
			If ExtraData.Data.Property("DebugTargetType") Then
				DataLine = SpecialData.Add();
				DataLine.ItemName = Processing.GetKeyPresentation("DebugTargetType");
				DataLine.ItemValue = Processing.GetDebugTargetTypePresentation(ExtraData.Data.DebugTargetType);
			EndIf;
			If ExtraData.Data.Property("Expression") Then
				DataLine = SpecialData.Add();
				DataLine.ItemName = Processing.GetKeyPresentation("Expression");
				DataLine.ItemValue = ExtraData.Data.Expression;
			EndIf;
			Items.DataViewPages.CurrentPage = Items.Auth_User;
		EndIf;
	EndIf;

EndProcedure

&AtServerNoContext
Function IsATrueEvenWithSimpleSpecialDataFilling(TrueEvent)    
				  
	TargetEvents = New Array;

	TargetEvents.Add("_$Data$_.SetPredefinedDataInitialization"); // установка инициализации предопределенных данных
	TargetEvents.Add("_$Data$_.NewPredefinedData"); // добавление предопределенных данных
	TargetEvents.Add("_$Data$_.UpdatePredefinedData"); // изменение предопределенных данных
	TargetEvents.Add("_$Data$_.DeletePredefinedData"); // удаление преодопределенных данных
	TargetEvents.Add("_$InfoBase$_.PredefinedDataUpdate");	// обновление предопределенных данных
	TargetEvents.Add("_$InfoBase$_.EventLogReduce"); // Информационная база. Сокращение журнала регистрации
	TargetEvents.Add("_$InfoBase$_.EventLogReduceError"); // Информационная база. Ошибка сокращения журнала регистрации
	TargetEvents.Add("_$InfoBase$_.EventLogSettingsUpdate"); // Информационная база. Изменение параметров журнала регистрации
	TargetEvents.Add("_$InfoBase$_.EventLogSettingsUpdateError"); //  Информационная база. Ошибка изменения параметров журнала регистрации
	TargetEvents.Add("_$InfoBase$_.InfoBaseAdmParamsUpdate"); // Информационная база. Изменение параметров информационной базы (устаревшее)
	TargetEvents.Add("_$InfoBase$_.InfoBaseAdmParamsUpdateError"); //  Информационная база. Ошибка изменения параметров информационной базы (устаревшее)
	TargetEvents.Add("_$InfoBase$_.ParametersUpdate"); // Информационная база. Изменение параметров информационной базы
	TargetEvents.Add("_$InfoBase$_.ParametersUpdateError"); // Информационная база. Ошибка изменения параметров информационной базы
    TargetEvents.Add("_$InfoBase$_.RoleUpdate"); // Информационная база. Изменение роли
	TargetEvents.Add("_$User$_.PermissionChange"); // Пользователи. Изменение прав доступа
	TargetEvents.Add("_$InfoBase$_.SessionLockChange"); // Информационная база. Изменение блокировки начала сеансов
	TargetEvents.Add("_$InfoBase$_.SessionLockChangeError"); // Информационная база. Ошибка изменения блокировки начала сеансов
	TargetEvents.Add("_$InfoBase$_.RegionalSettingsChange"); // Информационная база. Изменение блокировки начала сеансов
	TargetEvents.Add("_$InfoBase$_.RegionalSettingsChangeError"); // Информационная база. Ошибка изменения блокировки начала сеансов 	
	TargetEvents.Add("_$InfoBase$_.ConfigUpdate"); // Информационная база. Изменение конфигурации
	TargetEvents.Add("_$InfoBase$_.ConfigUpdateError"); // Информационная база. Ошибка изменения конфигурации
    TargetEvents.Add("_$InfoBase$_.DBConfigUpdate"); // Информационная база. Изменение конфигурации базы данных
	TargetEvents.Add("_$InfoBase$_.DBConfigUpdateError"); // Информационная база. Ошибка обновления конфигурации базы данных
	TargetEvents.Add("_$InfoBase$_.DBConfigBackgroundUpdateError"); // Информационная база. Ошибка фонового изменения конфигурации базы данных
		
	TargetEvents.Add("_$InfoBase$_.ConfigExtensionUpdateError"); // Информационная база. Ошибка изменения расширения конфигурации
	TargetEvents.Add("_$InfoBase$_.DBConfigExtensionInsert"); // Информационная база. Добавление расширения конфигурации базы данных
    TargetEvents.Add("_$InfoBase$_.DBConfigExtensionInsertError"); // Информационная база. Ошибка добавления расширения конфигурации базы данных
	TargetEvents.Add("_$InfoBase$_.DBConfigExtensionDelete"); // Информационная база. Удаление расширения конфигурации базы данных
	TargetEvents.Add("_$InfoBase$_.DBConfigExtensionDeleteError"); // Информационная база. Ошибка удаления расширения конфигурации базы данных
	
	TargetEvents.Add("_$Session$_.ConfigExtensionApplyError");	// ошибка применения расширения
	TargetEvents.Add("_$InfoBase$_.ConfigExtensionUpdate"); // изменение расширения конфигурации
	TargetEvents.Add("_$InfoBase$_.DBConfigExtensionUpdate"); // изменение расширения конфигурации БД
	
	TargetEvents.Add("_$Session$_.ExternalDataProcessorConnect"); //Сеанс. Подключение внешней обработки
	TargetEvents.Add("_$Session$_.ExternalDataProcessorConnectError"); //Сеанс. Ошибка подключения внешней обработки
    TargetEvents.Add("_$Session$_.ExternalReportConnect"); // Сеанс. Подключение внешнего отчета
	TargetEvents.Add("_$Session$_.ExternalReportConnectError"); // Сеанс. Ошибка подключения внешнего отчета  
	
	TargetEvents.Add("_$Session$_.AddInAttach"); // Сеанс. Подключение внешней компоненты
	TargetEvents.Add("_$Session$_.AddInAttachError"); // Сеанс. Ошибка подключения внешней компоненты
    TargetEvents.Add("_$InfoBase$_.ExclusiveModeChange"); // Сеанс. Подключение внешнего отчета
	TargetEvents.Add("_$InfoBase$_.ExclusiveModeChangeError"); // Сеанс. Ошибка подключения внешнего отчета    
	
	TargetEvents.Add("_$InfoBase$_.SecurityProfileChange"); // Информационная база. Изменение профиля безопасности

	Return Not TargetEvents.Find(TrueEvent) = Undefined;
	
EndFunction  

&AtServer
Procedure FillSpecialDataFromStructure(Structure, Processing)
	
	For Each Item In Structure Do
		
		DataLine = SpecialData.Add();
		DataLine.ItemName = Processing.GetKeyPresentation(Item.Key);
		DataLine.ItemValue = String(Item.Value);
		
	EndDo;
	
	SpecialData.Sort("ItemName ASC");
	
EndProcedure

&AtServer
Procedure CreateDataGrid(FormItem, DataTable, ConvertNames = False)
	
	Var Columns, Column, DeleteProps, MyProps, NewData, Item, Name;
	
	Processing = FormAttributeToValue("Object");
	Columns = GetAttributes("AccessData");
	DeleteProps = New Array;
	For Each Column In Columns Do
		DeleteProps.Add(Column.Path + "." + Column.Name);
	EndDo;
	
	If DataTable <> Undefined Then
		// add needed columns to ValueTable and delete older columns
		MyProps = New Array;
		For Each Column In DataTable.Columns Do
			If ConvertNames Then
				Name = Processing.TermRu2En(Column.Name);
			Else
				Name = Column.Name;
			EndIf;
			MyProps.Add(New FormAttribute(Column.Name, New TypeDescription("String"), "AccessData", Processing.GetKeyPresentation(Name), False));
		EndDo;
		ChangeAttributes(MyProps, DeleteProps);
		// add form items
		For Each Column In DataTable.Columns Do
			Item = Items.Add("AccessData"+Column.Name, Type("FormField"), FormItem);
			Item.DataPath = "AccessData."+Column.Name;
			If ConvertNames Then
				Name = Processing.TermRu2En(Column.Name);
			Else
				Name = Column.Name;
			EndIf;
			Item.Title = Processing.GetKeyPresentation(Name);
		EndDo;
		// convert data from event data to form data
		For Each DataLine In DataTable Do
			NewData = AccessData.Add();
			For Each Column In DataTable.Columns Do
				NewData[Column.Name] = DataLine[Column.Name];
			EndDo;
		EndDo;
	Else
		MyProps = New Array;
		// add needed columns to ValueTable and delete older columns
		MyProps.Add(New FormAttribute("Empty", New TypeDescription("String"), "AccessData", " ", False));
		ChangeAttributes(MyProps, DeleteProps);
		// add form items
		Item = Items.Add("AccessDataEmpty", Type("FormField"), FormItem);
		Item.DataPath = "AccessData.Empty";
		Item.Title = "";
	EndIf;
	
EndProcedure

#EndRegion





