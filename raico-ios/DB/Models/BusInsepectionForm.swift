//
//  Bus.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/9/24.
//

import Foundation
import RealmSwift

extension Object {
    func absorbProperties(from sourceModel: Object) {
        let schema = sourceModel.objectSchema
        for property in schema.properties {
            guard let value = sourceModel.value(forKey: property.name) else {
                self.setValue(nil, forKey: property.name)
                continue
            }
            
            switch property.type {
            case .int, .string, .bool:
                self.setValue(value, forKey: property.name)
            default:
                break
            }
        }
    }
}

class BusInspectionNote: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id = UUID().uuidString
    @Persisted var dateCreated: String = DateTimeTools.currentTimestamp()
    @Persisted var dateUpdated: String = DateTimeTools.currentTimestamp()
    @Persisted var enteredById: String = ""
    @Persisted var enteredByName: String = ""
    @Persisted var inspectionFormId: String = ""
    @Persisted var inspectionFormField: String = ""
    @Persisted var mechanicId: String = ""
    @Persisted var mechanicName: String = ""
    @Persisted var note: String = ""
    
    @Persisted var busUUID: String = ""
    @Persisted var countyId: String = ""
    @Persisted var countyName: String = ""
    @Persisted var state: String = ""
    
}

class BusInspectionForm: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id = UUID().uuidString
    
    @Persisted var dateCreated: String = DateTimeTools.currentTimestamp()
    @Persisted var dateUpdated: String = DateTimeTools.currentTimestamp()
    
    @Persisted var vehicleUUID: String = ""
    @Persisted var vehicleId: String = ""
    @Persisted var vehicleMilage: String = ""
    @Persisted var licensePlate: String = ""
    
    @Persisted var isStateLevel: Bool = false
    @Persisted var state: String = ""
    @Persisted var countyName: String = ""
    @Persisted var countyId: String = ""
    @Persisted var status: String = "pending"
    
    @Persisted var inspectionDate: String = ""
    @Persisted var chassisMonthYear: String = ""
    @Persisted var bodyMonthYear: String = ""
    @Persisted var ovwrFR: String = ""
    
    @Persisted var localInspectorName: String = ""
    @Persisted var stateInspectorName: String = ""
    @Persisted var localMechanicNameOne: String = ""
    @Persisted var localMechanicNameTwo: String = ""
    @Persisted var stateMechanicNameOne: String = ""
    @Persisted var stateMechanicNameTwo: String = ""
    
    @Persisted var comments: String = ""
    
    @Persisted var enableUnderHoodSection: Bool = true
    @Persisted var commentUnderHoodSection: String = ""
    // A. UNDER HOOD
    @Persisted var enableVisibleLeakage: Bool = true
    @Persisted var visibleLeakage: Bool = false

    @Persisted var enableMasterCylinderBrakeFluid: Bool = true
    @Persisted var masterCylinderBrakeFluid: Bool = false

    @Persisted var enablePowerSteeringFluid: Bool = true
    @Persisted var powerSteeringFluid: Bool = false

    @Persisted var enableBeltsConditionTension: Bool = true
    @Persisted var beltsConditionTension: Bool = false

    @Persisted var enableFluidHosesTransmissionLinesConnections: Bool = true
    @Persisted var fluidHosesTransmissionLinesConnections: Bool = false

    
    @Persisted var enableInteriorSection: Bool = true
    @Persisted var commentInteriorSection: String = ""
    // B. INTERIOR
    @Persisted var enableEntranceDoorStepWellHandrailDecal: Bool = true
    @Persisted var entranceDoorStepWellHandrailDecal: Bool = false

    @Persisted var enableHornGaugesDashLightsABSLight: Bool = true
    @Persisted var hornGaugesDashLightsABSLight: Bool = false

    @Persisted var enableNoiseSuppressionSwitch: Bool = true
    @Persisted var noiseSuppressionSwitch: Bool = false

    @Persisted var enableHeaterDefrosterFanACSystem: Bool = true
    @Persisted var heaterDefrosterFanACSystem: Bool = false

    @Persisted var enableWindshieldWipersBladesWashers: Bool = true
    @Persisted var windshieldWipersBladesWashers: Bool = false

    @Persisted var enableNeutralSafetySystemGearShiftOperation: Bool = true
    @Persisted var neutralSafetySystemGearShiftOperation: Bool = false

    @Persisted var enableSteeringWheelFreePlayTilt: Bool = true
    @Persisted var steeringWheelFreePlayTilt: Bool = false

    @Persisted var enableLowAirWarningLightBuzzer: Bool = true
    @Persisted var lowAirWarningLightBuzzer: Bool = false

    @Persisted var enableInteriorLightsIndicatorLights: Bool = true
    @Persisted var interiorLightsIndicatorLights: Bool = false

    @Persisted var enableWindshieldOtherGlassObstructionsLatches: Bool = true
    @Persisted var windshieldOtherGlassObstructionsLatches: Bool = false

    @Persisted var enableCrashPadsSeatsStanchionsMounting: Bool = true
    @Persisted var crashPadsSeatsStanchionsMounting: Bool = false

    @Persisted var enableFloorTrimInteriorHeaderPanels: Bool = true
    @Persisted var floorTrimInteriorHeaderPanels: Bool = false

    @Persisted var enableFireExtinguisherMounting: Bool = true
    @Persisted var fireExtinguisherMounting: Bool = false

    @Persisted var enableReflectiveTrianglesBox: Bool = true
    @Persisted var reflectiveTrianglesBox: Bool = false

    @Persisted var enableFirstAidKitBodyFluidKitMounting: Bool = true
    @Persisted var firstAidKitBodyFluidKitMounting: Bool = false

    @Persisted var enableEmergencyExitsOperationWarningsLabeling: Bool = true
    @Persisted var emergencyExitsOperationWarningsLabeling: Bool = false

    @Persisted var enableInteriorClean: Bool = true
    @Persisted var interiorClean: Bool = false

    @Persisted var enableDriverSeatBeltHarnessBeltCuttersWarningDecal: Bool = true
    @Persisted var driverSeatBeltHarnessBeltCuttersWarningDecal: Bool = false

    @Persisted var enableDriverMirrorSunVisor: Bool = true
    @Persisted var driverMirrorSunVisor: Bool = false

    @Persisted var enableAerosolsFlammables: Bool = true
    @Persisted var aerosolsFlammables: Bool = false

    @Persisted var enableUnauthorizedEquipmentTrashCans: Bool = true
    @Persisted var unauthorizedEquipmentTrashCans: Bool = false

    
    @Persisted var enableExteriorSection: Bool = true
    @Persisted var commentExteriorSection: String = ""
    // C. EXTERIOR
    @Persisted var enableHeadParkTailLightsDimmerSwitchTag: Bool = true
    @Persisted var headParkTailLightsDimmerSwitchTag: Bool = false

    @Persisted var enableClearanceLightsLens: Bool = true
    @Persisted var clearanceLightsLens: Bool = false

    @Persisted var enableDirectionalEmergencyFlashersLens: Bool = true
    @Persisted var directionalEmergencyFlashersLens: Bool = false

    @Persisted var enableOverheadFlashersLens: Bool = true
    @Persisted var overheadFlashersLens: Bool = false

    @Persisted var enableDriverAlertSignStrobeLight: Bool = true
    @Persisted var driverAlertSignStrobeLight: Bool = false

    @Persisted var enableBrakeBackupLightsBackupAlarm: Bool = true
    @Persisted var brakeBackupLightsBackupAlarm: Bool = false

    @Persisted var enableReflectorsReflectiveMaterialSchoolBusDecal: Bool = true
    @Persisted var reflectorsReflectiveMaterialSchoolBusDecal: Bool = false

    @Persisted var enableStopArmConditionOperation: Bool = true
    @Persisted var stopArmConditionOperation: Bool = false

    @Persisted var enableExteriorMirrorsConditionOperation: Bool = true
    @Persisted var exteriorMirrorsConditionOperation: Bool = false

    @Persisted var enableBodyDamagePaintLetteringBumpersNumbers: Bool = true
    @Persisted var bodyDamagePaintLetteringBumpersNumbers: Bool = false

    @Persisted var enableTiresTreadDepth: Bool = true
    @Persisted var tiresTreadDepth: Bool = false

    @Persisted var enableWheelsLugNuts: Bool = true
    @Persisted var wheelsLugNuts: Bool = false

    @Persisted var enableCrossgateMagnetConditionOperationCradle: Bool = true
    @Persisted var crossgateMagnetConditionOperationCradle: Bool = false

    @Persisted var enableDecalsNoTrespassingHandicap: Bool = true
    @Persisted var decalsNoTrespassingHandicap: Bool = false

    @Persisted var enableExteriorClean: Bool = true
    @Persisted var exteriorClean: Bool = false

    
    @Persisted var enableUnderBusection: Bool = true
    @Persisted var commentUnderBusection: String = ""
    // D. UNDER BUS
    @Persisted var enableDragLinkIdlerArmCenterLink: Bool = true
    @Persisted var dragLinkIdlerArmCenterLink: Bool = false

    @Persisted var enableTieRodEnds: Bool = true
    @Persisted var tieRodEnds: Bool = false

    @Persisted var enableKingPinsBushingsBearings: Bool = true
    @Persisted var kingPinsBushingsBearings: Bool = false

    @Persisted var enableSteeringSectorSteeringArmMounting: Bool = true
    @Persisted var steeringSectorSteeringArmMounting: Bool = false

    @Persisted var enableFrontSpringsShacklesClampsBushingsPins: Bool = true
    @Persisted var frontSpringsShacklesClampsBushingsPins: Bool = false

    @Persisted var enableShocksAirBags: Bool = true
    @Persisted var shocksAirBags: Bool = false

    @Persisted var enableExhaustSystemMountingWrap: Bool = true
    @Persisted var exhaustSystemMountingWrap: Bool = false

    @Persisted var enableDriveShaftGuardsUJointsBearings: Bool = true
    @Persisted var driveShaftGuardsUJointsBearings: Bool = false

    @Persisted var enableBodyMountsBoltsTieDowns: Bool = true
    @Persisted var bodyMountsBoltsTieDowns: Bool = false

    @Persisted var enableRearSpringsShacklesClampsBushingsPins: Bool = true
    @Persisted var rearSpringsShacklesClampsBushingsPins: Bool = false

    @Persisted var enableFuelTankGuardCapHosesLines: Bool = true
    @Persisted var fuelTankGuardCapHosesLines: Bool = false

    @Persisted var enableGreaseSeals: Bool = true
    @Persisted var greaseSeals: Bool = false

    @Persisted var enableFrameCrossMembersTorsionBar: Bool = true
    @Persisted var frameCrossMembersTorsionBar: Bool = false

    
    @Persisted var enableBrakesSection: Bool = true
    @Persisted var commentBrakesSection: String = ""
    // E. BRAKES
    @Persisted var enableVisibleAudibleLeaks: Bool = true
    @Persisted var visibleAudibleLeaks: Bool = false

    @Persisted var enableHydraulicLinesHosesBoosters: Bool = true
    @Persisted var hydraulicLinesHosesBoosters: Bool = false

    @Persisted var enableWheelCylindersCalipersRotors: Bool = true
    @Persisted var wheelCylindersCalipersRotors: Bool = false

    @Persisted var enablePedalPadsFadePulling: Bool = true
    @Persisted var pedalPadsFadePulling: Bool = false

    @Persisted var enableAirChambersValvesLines: Bool = true
    @Persisted var airChambersValvesLines: Bool = false

    @Persisted var enableSlackAdjustorsLinkageBushings: Bool = true
    @Persisted var slackAdjustorsLinkageBushings: Bool = false

    @Persisted var enableStorageTanksAirOther: Bool = true
    @Persisted var storageTanksAirOther: Bool = false

    @Persisted var enableBrakeAdjustment: Bool = true
    @Persisted var brakeAdjustment: Bool = false

    @Persisted var enableParkingEmergencyBrake: Bool = true
    @Persisted var parkingEmergencyBrake: Bool = false

    @Persisted var enableAirDiscCalipers: Bool = true
    @Persisted var airDiscCalipers: Bool = false

    @Persisted var enableBrakeLiningPadThickness: Bool = true
    @Persisted var brakeLiningPadThickness: Bool = false

    @Persisted var enableBrakeDrumsRotors: Bool = true
    @Persisted var brakeDrumsRotors: Bool = false

    @Persisted var enableFootValve: Bool = true
    @Persisted var footValve: Bool = false

    
    @Persisted var enableSpecialNeedsSection: Bool = true
    @Persisted var commentSpecialNeedsSection: String = ""
    // F. SPECIAL NEEDS/WHEELCHAIR LIFT
    @Persisted var enableProperOperationAccessDoorLighting: Bool = true
    @Persisted var properOperationAccessDoorLighting: Bool = false

    @Persisted var enableSpringsMountingAlignment: Bool = true
    @Persisted var springsMountingAlignment: Bool = false

    @Persisted var enableWornOrMissingPinsHingesLatchesPivotsBushing: Bool = true
    @Persisted var wornOrMissingPinsHingesLatchesPivotsBushing: Bool = false

    @Persisted var enableFittingsLinesLeaksCylinderStressCracks: Bool = true
    @Persisted var fittingsLinesLeaksCylinderStressCracks: Bool = false

    @Persisted var enableElectricConnectionsMicroSwitchesController: Bool = true
    @Persisted var electricConnectionsMicroSwitchesController: Bool = false

    @Persisted var enableCoversSignsWarningLabels: Bool = true
    @Persisted var coversSignsWarningLabels: Bool = false

    @Persisted var enableLiftPlatformImpactSafetyBarrierLightCables: Bool = true
    @Persisted var liftPlatformImpactSafetyBarrierLightCables: Bool = false

    @Persisted var enableControlCableConditionSecurement: Bool = true
    @Persisted var controlCableConditionSecurement: Bool = false

    @Persisted var enableWheelchairTieDownsTrackCleanBag: Bool = true
    @Persisted var wheelchairTieDownsTrackCleanBag: Bool = false

    @Persisted var enableSafetySeatsSeatBeltsChildRestraints: Bool = true
    @Persisted var safetySeatsSeatBeltsChildRestraints: Bool = false

    @Persisted var enableWarningLampsBuzzerHandicapDecals: Bool = true
    @Persisted var warningLampsBuzzerHandicapDecals: Bool = false

    @Persisted var enableEvacuationDevicesMounting: Bool = true
    @Persisted var evacuationDevicesMounting: Bool = false

    @Persisted var enableMedicalSupportEquipmentDecals: Bool = true
    @Persisted var medicalSupportEquipmentDecals: Bool = false

    

    
}
