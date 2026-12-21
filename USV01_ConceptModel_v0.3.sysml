// =====================================================================
// USV-01 Concept Model v0.2  -  SysML v2 textual notation
// Team Curie · MASS Concept Study · Technical Leadership Program 2026-2027
// AI draft 22 Oct 2026 - pending team review (log the review in the AI evidence log)
//
// Content comes from: CONOPS v0.1 (modes, MRCs, S1, S2, A1-A7, ON-01..ON-12),
// System_Definition_v0.1 (functions F-01..F-22, requirements v0.2, transitions T-01..T-12).
// New in this file (marked NEW): backhaul ladder states and REQ-MSN-006.
// 24 Nov 2026: added package Antennas (REQ-ANT-001..007) and hazard link H-23 (RF interference).
// 26 Nov 2026: added REQ-NAV-003/004, REQ-COL-002 and package Environment (REQ-ENV-001) from the sponsor case-study deck review.
// 10 Dec 2026: REQ-MSN-007 service capacity (D-35); package Regulations (RT-01..RT-20) and trace chains C1-C5 (task 11); REQ-ANC-003 and RT-20 (anchoring bans), REQ-ANC-002 modified (stuck anchor); REQ-STN-001 station-keeping order (D-36); REQ-PRIV-001 GDPR (D-37), RT-12; REQ-AIS-001 Class A AIS (D-38).
// 17 Dec 2026: consistency patch applied (state-machine reachability & MRC3 entry on T09/T10, RespondToLossOfAllC2 merge & guarded path switching, accept-clause typing, requirement attributes, traceability links, and USV01 simulation parameters).
// 26 Nov 2026 (later): hull 23.9 m (D-26), ON-13 rescue shelter max 8 persons (D-27), package Modules REQ-MOD-001..002 (D-28).
// 11 Dec 2026 - v0.2: team decisions applied (SysML tasks 1-9): base 30 nm design case (D-20), endurance 48 h design (D-21),
//   backhaul ladder LEO satellite -> shore radio -> local only, three independent C2 paths with 3 s / 5 s / 10 s timing (D-19),
//   REQ-REG-001 as gap finding F-05 (D-32), rescued persons not passengers (D-29), new REQ-OPS-001 (D-18), REQ-REG-002 (D-33),
//   REQ-FB-002 and REQ-ESTOP-001; package Verification VC-C3, VC-C1, VC-BH, VC-ISO, VC-ODD, VC-PWR (from the team demonstrator).
//   Not in this file: the other communication requirements (REQ-BH-*, REQ-C2-004..011) from the Communication System doc,
//   which the team entered directly in SysON (task 7). SysON remains the master.
//
// Not yet checked by a SysML v2 tool - run it through the chosen tool's parser
// on import and log any syntax fixes as AI defects.
// Bracketed values in requirement text are provisional (sponsor baseline 8 Oct 2026).
// =====================================================================

package USV01_ConceptModel {
    private import ScalarValues::*;

    // -----------------------------------------------------------------
    // 1. OPERATIONAL NEEDS (from CONOPS v0.1 §11)
    // -----------------------------------------------------------------
    package OperationalNeeds {
        requirement def OperationalNeed {
            doc /* A stakeholder need taken from the CONOPS. Requirements derive from these. */
        }
        requirement <'ON-01'> restoreConnectivity : OperationalNeed { doc /* Restore responder connectivity within hours of tasking. */ }
        requirement <'ON-02'> coverWorkArea       : OperationalNeed { doc /* Cover the area where responders work, despite island shadowing. */ }
        requirement <'ON-03'> keepServiceAvailable: OperationalNeed { doc /* Keep the service available through the outage day. */ }
        requirement <'ON-04'> keepLocalService    : OperationalNeed { doc /* Keep local service when backhaul is lost. */ }
        requirement <'ON-05'> navigateSafely      : OperationalNeed { doc /* Navigate safely among mixed archipelago traffic. */ }
        requirement <'ON-06'> safeOnLossOfControl : OperationalNeed { doc /* Stay safe and predictable when all remote control is lost. */ }
        requirement <'ON-07'> isolateMissionNet   : OperationalNeed { doc /* Never let the mission network affect vessel control. */ }
        requirement <'ON-08'> clearOperatorPicture: OperationalNeed { doc /* Give the operator one clear picture of vessel and service state. */ }
        requirement <'ON-09'> protectSafetyLoads  : OperationalNeed { doc /* Protect vessel safety loads when energy runs short. */ }
        requirement <'ON-10'> detectTampering     : OperationalNeed { doc /* Detect and respond to tampering while unattended. */ }
        requirement <'ON-11'> stayInEnvelope      : OperationalNeed { doc /* Operate only inside a defined weather and sea envelope. */ }
        requirement <'ON-12'> recordEvidence      : OperationalNeed { doc /* Record evidence of every mission for review and verification. */ }
        requirement <'ON-13'> shelterStranded     : OperationalNeed { doc /* Shelter up to 8 stranded people until a rescue boat arrives (secondary mission, if in scope; regulatory gap). */ }
    }

    // -----------------------------------------------------------------
    // 1b. REGULATORY SOURCES AND TRACE CHAINS (NEW 10 Dec 2026, task 11)
    //     Merges the "Trace chains" tab of Regulatory_Applicability_Matrix_v0.5
    //     into the model, so every chain runs rule -> need -> requirement -> function
    //     in one place. Draft for Systems to check and copy into SysON.
    // -----------------------------------------------------------------
    package Regulations {
        requirement def RegulatorySource {
            attribute status : String;   // Binding | Reference | Conditional | Gap (matrix v0.5)
        }
        requirement <'RT-01'> colregStatusSignals : RegulatorySource {
            doc /* COLREG 1972 Rules 3(f)-(g), 27, 30 and Annex I: lights and shapes that show the vessel's state. */
            :>> status = "Binding";
        }
        requirement <'RT-02'> colregConduct : RegulatorySource {
            doc /* COLREG Rules 2, 5, 6, 7, 8, 9: lookout, safe speed, collision avoidance, narrow channels. */
            :>> status = "Binding";
        }
        requirement <'RT-04'> ts2500Trials : RegulatorySource {
            doc /* Transportstyrelsen guidelines for trials with smart ships (TS2500). */
            :>> status = "Reference";
        }
        requirement <'RT-05'> imoMassCode : RegulatorySource {
            doc /* IMO MASS Code: non-mandatory from 1 July 2026, mandatory planned 2032. */
            :>> status = "Reference";
        }
        requirement <'RT-06'> ukWorkboatCodeAnnex2 : RegulatorySource {
            doc /* MCA Workboat Code Edition 3, Annex 2: remotely operated unmanned vessels under 24 m. */
            :>> status = "Reference";
        }
        requirement <'RT-08'> spectrumLicencePTS : RegulatorySource {
            doc /* Lag (2022:482) om elektronisk kommunikation; PTS licensing of the temporary 5G cell. Gap finding D-32. */
            :>> status = "Binding";
        }
        requirement <'RT-10'> cybersecurityLawNIS2 : RegulatorySource {
            doc /* Cybersakerhetslag (2025:1506), NIS2 implementation; applies if the owner is in scope. */
            :>> status = "Conditional";
        }
        requirement <'RT-12'> gdprAndCameraLaw : RegulatorySource {
            doc /* GDPR (EU) 2016/679 and Kamerabevakningslag (2018:1200): personal data from cameras and the 5G service. */
            :>> status = "Conditional";
        }
        requirement <'RT-20'> localAnchoringBans : RegulatorySource {
            doc /* Sjotrafikforordningen (1986:300) 2 kap. 2 paragraph: county boards' anchoring bans (e.g. 01FS 2001:74, 208 areas in
                   Stockholm County), cable and nature-reserve bans, new bans in Notices to Mariners. Temporary exemptions possible
                   after consultation incl. Kustbevakningen. */
            :>> status = "Binding";
        }
        requirement <'RT-11'> iacsE26E27 : RegulatorySource {
            doc /* IACS Unified Requirements E26 and E27: cyber resilience of ships and on-board systems. */
            :>> status = "Reference";
        }
        requirement <'RT-18'> marpolAnnexI : RegulatorySource {
            doc /* MARPOL Annex I: prevention of pollution by oil (zero oily water discharge overboard). */
            :>> status = "Binding";
        }
    }

    // Rule -> operational need (a need depends on the rules it comes from)
    dependency from OperationalNeeds::'ON-05' to Regulations::'RT-01', Regulations::'RT-02', Regulations::'RT-06';
    dependency from OperationalNeeds::'ON-06' to Regulations::'RT-01', Regulations::'RT-04', Regulations::'RT-05', Regulations::'RT-06';
    dependency from OperationalNeeds::'ON-01' to Regulations::'RT-08';
    dependency from OperationalNeeds::'ON-02' to Regulations::'RT-08';
    dependency from OperationalNeeds::'ON-07' to Regulations::'RT-04', Regulations::'RT-10', Regulations::'RT-11';
    dependency from OperationalNeeds::'ON-09' to Regulations::'RT-18';
    dependency from OperationalNeeds::'ON-11' to Regulations::'RT-20';
    dependency from OperationalNeeds::'ON-12' to Regulations::'RT-12';

    // The five showcase chains, end to end (need -> requirement and requirement -> function links are further down):
    // C1  RT-01, RT-06        -> ON-05, ON-06 -> REQ-COL-001 (rev. A)        -> stayInControl.signalStatus
    // C2  RT-02               -> ON-05        -> REQ-ODD-001, REQ-NAV-001    -> stayInControl.manageModes, moveSafely.avoidCollision
    // C3  RT-04, RT-05, RT-06 -> ON-06        -> REQ-FB-001, REQ-C2-002      -> stayInControl.enterMRC, stayInControl.exchangeC2, stayInControl.monitorC2
    // C4  RT-08               -> ON-01, ON-02 -> REQ-REG-001                 -> serveUsers.radioAccess (gap finding D-32: PTS licence assumed)
    // C5  RT-04, RT-10, RT-11 -> ON-07        -> REQ-C2-001                  -> protect.isolate

    // -----------------------------------------------------------------
    // 2. REQUIREMENTS VIEW (Requirements baseline v0.2 + REQ-MSN-006)
    //    Grouped in packages = the requirement view's containment tree.
    // -----------------------------------------------------------------
    package Requirements {
        private import OperationalNeeds::*;

        requirement def SystemRequirement {
            doc /* One 'shall', verifiable, with a verification method. */
            attribute verificationMethod : String;   // I = inspection, A = analysis, D = demonstration, T = test
            attribute origin : String;               // v0.7, NEW (AI), rev. A, RESERVED
        }

        package Mission {
            requirement <'REQ-MSN-001'> deploymentTime : SystemRequirement {
                doc /* The MASS shall establish temporary communications service for authorized emergency-response
                       users within [T_deploy] (prov. 4 h) of mission authorization, for a service area 20 to [D] (30 nm, design case)
                       from the home base. */
                attribute tDeploy_h : Real = 4.0;
                attribute baseDistanceMin_nm : Real = 20.0;
                attribute baseDistance_nm : Real = 30.0;   // design case (D-20)
                :>> verificationMethod = "A + D"; :>> origin = "v0.7; updated 11 Dec (D-20)";
            }
            requirement <'REQ-MSN-002'> coverageRadius : SystemRequirement {
                doc /* The MASS shall provide service to user equipment within [R] (prov. 3 km) of the station where line of sight exists. */
                attribute radius_km : Real = 3.0;
                :>> verificationMethod = "A"; :>> origin = "v0.7";
            }
            requirement <'REQ-MSN-003'> serviceAvailability : SystemRequirement {
                doc /* The MASS shall keep the service Active or Degraded (local only) for at least [A] (prov. 95 %) of on-station time. */
                attribute availability_pct : Real = 95.0;
                :>> verificationMethod = "A + D"; :>> origin = "v0.7";
            }
            requirement <'REQ-MSN-004'> endurance : SystemRequirement {
                doc /* The MASS shall sustain service for at least [T_end] (48 h, design case; 24 h minimum) on station while retaining
                       at least [E_res] (prov. 20 %) of usable energy for return. */
                attribute tEnduranceMin_h : Real = 24.0;
                attribute tEndurance_h : Real = 48.0;     // design case (D-21); E2 change case: 48 h -> 72 h
                attribute energyReserve_pct : Real = 20.0;
                :>> verificationMethod = "A"; :>> origin = "v0.7; updated 11 Dec (D-21)";
            }
            requirement <'REQ-MSN-005'> localServiceOnBackhaulLoss : SystemRequirement {
                doc /* When backhaul is lost, the mission payload shall continue local service between attached users through the onboard core. */
                :>> verificationMethod = "D"; :>> origin = "v0.7";
            }
            requirement <'REQ-MSN-006'> backhaulFailover : SystemRequirement {
                doc /* When the active backhaul path fails, the payload shall switch to the next available path in the order
                       LEO satellite service, shore radio link, within [t_bh] (prov. 60 s), and shall report the active path to
                       the ROC. If no path is available it shall enter Degraded (local only). */
                attribute tFailover_s : Real = 60.0;
                :>> verificationMethod = "D"; :>> origin = "NEW (AI); order fixed 11 Dec (task 3)";
            }
            // NEW 10 Dec 2026 - capacity, now that island residents are users too (D-22, D-35)
            requirement <'REQ-MSN-007'> serviceCapacity : SystemRequirement {
                doc /* The 5G service shall serve at least [n_resp] (50) responder devices with priority and at least
                       [n_res] (500) resident devices on a best-effort basis, over a shared backhaul of at least
                       [bh_down] (50 Mbit/s) down and [bh_up] (10 Mbit/s) up. */
                attribute nResponderDevices : Integer = 50;
                attribute nResidentDevices : Integer = 500;
                attribute backhaulDown_Mbps : Real = 50.0;
                attribute backhaulUp_Mbps : Real = 10.0;
                :>> verificationMethod = "A + T"; :>> origin = "Team decision 10 Dec (D-35)";
            }
        }

        package CommandAndControl {
            requirement <'REQ-C2-001'> missionNetworkIsolation : SystemRequirement {
                doc /* Loss or compromise of the mission network shall not degrade vessel C2 or navigation functions;
                       no data shall flow from the payload domain to the vessel domain. */
                :>> verificationMethod = "A + D"; :>> origin = "v0.7 (refined)";
            }
            requirement <'REQ-C2-002'> dissimilarBackupC2 : SystemRequirement {
                doc /* The MASS shall provide three independent C2 paths: (A) cellular when available, (B) a satellite service on a
                       different provider and terminal from the payload backhaul, and (C) line-of-sight radio to a shore or island
                       station. No safety function shall depend on path A. A lost path shall be detected within [t_lost] (prov. 3 s)
                       and the next path in use within [t_switch] (prov. 5 s). */
                attribute tPathLost_s : Real = 3.0;
                attribute tSwitch_s : Real = 5.0;
                :>> verificationMethod = "I + A + D"; :>> origin = "v0.7; three paths 11 Dec (D-19, task 4)";
            }
            requirement <'REQ-C2-003'> noCommonSatelliteService : SystemRequirement {
                doc /* The satellite C2 link (path B) and the payload backhaul shall not depend on the same satellite service or terminal. */
                :>> verificationMethod = "I + A"; :>> origin = "NEW (AI); clarified vs path A/B";
            }
        }

        package OperatingEnvelope {
            requirement <'REQ-ODD-001'> oddMonitoring : SystemRequirement {
                doc /* Each safety-relevant autonomous or remote function shall determine whether current operating conditions remain within its defined ODD. */
                :>> verificationMethod = "A + D"; :>> origin = "v0.7";
            }
            requirement <'REQ-ODD-002'> departureWeatherGate : SystemRequirement {
                doc /* The ROC shall not authorize departure when the forecast for the mission period exceeds the operating envelope (prov. sea state 4). */
                :>> verificationMethod = "D"; :>> origin = "NEW (AI)";
            }
        }

        package FallbackAndSignals {
            requirement <'REQ-FB-001'> enterMRC : SystemRequirement {
                doc /* The MASS shall enter M4 Degraded within [t_deg] (prov. 10 s), MRC-1 within [t_MRC] (prov. 30 s) of losing all external C2,
                       and escalate to MRC-2 or MRC-3 if C2 is not restored within [t_esc] (prov. 120 s) from total C2 loss. */
                attribute tDegraded_s : Real = 10.0;
                attribute tMRC_s : Real = 30.0;
                attribute tEscalate_s : Real = 120.0;
                :>> verificationMethod = "D"; :>> origin = "v0.7; M4 10 s & t0 clock clarified (D-23)";
            }
            requirement <'REQ-FB-002'> stayInMRCUntilReleased : SystemRequirement {
                doc /* Once in a minimum-risk condition, the MASS shall stay in it after C2 is restored until an operator has
                       reviewed the event and released the vessel; commands queued during the outage shall be discarded. */
                :>> verificationMethod = "D"; :>> origin = "Communication System doc v0.1 (24 Nov), task 7";
            }
            requirement <'REQ-ESTOP-001'> hardWiredEmergencyStop : SystemRequirement {
                doc /* The MASS shall have a hard-wired emergency stop of propulsion that works independently of all software and
                       of the C2 paths, operable on board and on command from the ROC. */
                :>> verificationMethod = "I + T"; :>> origin = "Communication System doc v0.1 (24 Nov), task 7";
            }
            requirement <'REQ-COL-001'> statusSignals : SystemRequirement {
                doc /* On loss of all external C2, the MASS shall within [t_MRC] (prov. 30 s) exhibit not-under-command lights and shapes and
                       set AIS status 'not under command'; on entering MRC-2 it shall exhibit anchor signals and set AIS status 'at anchor'. */
                attribute tMRC_s : Real = 30.0;
                :>> verificationMethod = "I + D"; :>> origin = "rev. A (chain C1)";
            }
            requirement <'REQ-COL-002'> soundSignals : SystemRequirement {
                doc /* The MASS shall carry a sound-signalling appliance meeting COLREG Annex III for its length and give manoeuvring,
                       restricted-visibility and not-under-command signals (Rules 34-35) automatically or on ROC command, without crew. */
                :>> verificationMethod = "I + T"; :>> origin = "NEW (sponsor case-study deck)";
            }
            requirement <'REQ-SIG-001'> poweredShapes : SystemRequirement {
                doc /* The MASS shall display COLREG shapes without crew intervention, using a powered mechanism controlled by the mode manager. */
                :>> verificationMethod = "I + D"; :>> origin = "NEW (AI)";
            }
        }

        package Navigation {
            requirement <'REQ-NAV-001'> lookoutAndAvoidance : SystemRequirement {
                doc /* The MASS shall detect and track vessels and obstacles in all directions within [R_det] (prov. 2 nm), day and night,
                       using at least two independent sensor types, present them to the ROC, and initiate avoiding action consistent
                       with COLREG Rules 8 and 9. */
                attribute rDetect_nm : Real = 2.0;
                :>> verificationMethod = "A + D"; :>> origin = "NEW (chain C2)";
            }
            requirement <'REQ-NAV-002'> gnssIntegrity : SystemRequirement {
                doc /* The MASS shall detect loss of GNSS position integrity within [t_int] (prov. 10 s) and continue navigation on INS
                       and radar fixing while alerting the ROC. */
                attribute tIntegrity_s : Real = 10.0;
                :>> verificationMethod = "A + D"; :>> origin = "NEW (AI)";
            }
            // NEW 26 Nov 2026 - from review of the sponsor's MASS case-study deck
            requirement <'REQ-NAV-003'> nonAisDetection : SystemRequirement {
                doc /* The MASS shall detect small craft without AIS (kayak size) at >= [r_small] (prov. 0.5 nm) in sea state <= 3,
                       day and night, by fusing X-band radar with day and thermal cameras, and present each track to the ROC. */
                attribute rSmall_nm : Real = 0.5;
                :>> verificationMethod = "A + T"; :>> origin = "NEW (sponsor case-study deck)";
            }
            requirement <'REQ-NAV-004'> acousticLookout : SystemRequirement {
                doc /* The MASS shall pick up sound signals from other vessels and relay them, with bearing where possible, to the ROC
                       within [t_audio] (prov. 2 s), as the 'hearing' part of the COLREG Rule 5 lookout. */
                attribute tAudio_s : Real = 2.0;
                :>> verificationMethod = "T"; :>> origin = "NEW (sponsor case-study deck)";
            }
            // NEW 10 Dec 2026 - AIS (D-38)
            requirement <'REQ-AIS-001'> aisClassA : SystemRequirement {
                doc /* The MASS shall carry a Class A AIS transponder that transmits continuously, with navigation status set
                       automatically by the mode manager (needed for REQ-COL-001; Class B sends no navigation status), and receives
                       AIS targets as one input to collision avoidance. Own position from the integrity-checked GNSS (REQ-NAV-002);
                       received targets cross-checked with radar. MMSI and ship radio licence from PTS. The vessel name shall show
                       that it is uncrewed (e.g. 'USV-01 UNCREWED'). Military variant: AIS may be switched off on command for
                       security (future work, D-34). */
                :>> verificationMethod = "I + D"; :>> origin = "Team 10 Dec (D-38)";
            }
        }

        package StationKeeping {
            requirement <'REQ-STN-001'> holdPosition : SystemRequirement {
                doc /* Station keeping shall follow this order: (1) anchor at the planned station; (2) if anchoring there is not
                       possible or not allowed (ban, depth, seabed, stuck anchor), move to a pre-planned second anchoring position
                       that still gives the required coverage; (3) if no such position exists, hold position on propulsion within
                       [r_hold] (prov. 50 m) of the station in the design weather of the operating envelope.
                       MODIFIED 10 Dec 2026 (team review: second position; radius kept at 50 m, about two hull lengths). */
                attribute rHold_m : Real = 50.0;
                :>> verificationMethod = "A + D"; :>> origin = "NEW (AI), modified by team 10 Dec";
            }
            requirement <'REQ-ANC-001'> remoteAnchoring : SystemRequirement {
                doc /* The MASS shall anchor and weigh anchor on remote command, and detect anchor dragging beyond [d_drag] (prov. 30 m)
                       within [t_drag] (prov. 60 s), alerting the ROC. */
                attribute dDrag_m : Real = 30.0;
                attribute tDrag_s : Real = 60.0;
                :>> verificationMethod = "D"; :>> origin = "NEW (AI)";
            }
            requirement <'REQ-ANC-002'> emergencyAnchorRelease : SystemRequirement {
                doc /* The ROC shall be able to release the anchor chain remotely in an emergency, including when the anchor is stuck
                       and cannot be weighed within [t_weigh] (prov. 15 min). On release the MASS shall record the position of the
                       released anchor and chain and report it to the ROC for recovery and a notice to mariners, then continue its
                       mission or return. MODIFIED 10 Dec 2026 (team review: stuck anchor). */
                attribute tWeighMax_min : Real = 15.0;
                :>> verificationMethod = "I + D"; :>> origin = "NEW (AI), modified by team 10 Dec";
            }
            // NEW 10 Dec 2026 - where anchoring is allowed (RT-20)
            requirement <'REQ-ANC-003'> lawfulAnchoringPosition : SystemRequirement {
                doc /* Mission planning shall select anchoring positions only outside charted anchoring bans, cable and pipeline
                       zones, fairways, restricted and protected areas, in water no deeper than [d_anchor] (prov. 30 m), using current
                       charts and notices to mariners. Each base shall keep a list of checked anchoring positions for MRC-2. */
                attribute dAnchorMax_m : Real = 30.0;
                :>> verificationMethod = "I + A"; :>> origin = "Team 10 Dec (RT-20)";
            }
        }

        package Power {
            requirement <'REQ-PWR-001'> loadShedding : SystemRequirement {
                doc /* The power system shall shed mission-payload loads before any safety-critical load when available power falls below [P] kW. */
                attribute pShedThreshold_kW : Real;
                :>> verificationMethod = "A + D"; :>> origin = "v0.7";
            }
            requirement <'REQ-PWR-002'> returnOnReserve : SystemRequirement {
                doc /* The MASS shall continuously estimate remaining energy and initiate return (MRC-3) when it reaches the return reserve
                       for the current position and weather. */
                :>> verificationMethod = "A + D"; :>> origin = "NEW (AI)";
            }
        }

        package OperatorAndService {
            requirement <'REQ-HMI-001'> operatorPicture : SystemRequirement {
                doc /* The ROC shall present active mode, vessel position, C2 status, mission-network status, key health states and
                       critical alerts within [t] s of occurrence. */
                attribute tHmiLatency_s : Real;
                :>> verificationMethod = "D"; :>> origin = "v0.7";
            }
            requirement <'REQ-HMI-002'> alarmPrioritization : SystemRequirement {
                doc /* The ROC shall prioritize alarms so that no more than [n] (prov. 3) critical alarms are presented at once, the rest grouped by cause. */
                attribute nMaxCriticalAlarms : Integer = 3;
                :>> verificationMethod = "D"; :>> origin = "NEW (AI)";
            }
            requirement <'REQ-SVC-001'> serviceStateReport : SystemRequirement {
                doc /* The payload shall report its service state (Off / Active / Degraded) and number of attached users to the ROC at least
                       every [t_svc] (prov. 60 s) via the backhaul. */
                attribute tServiceReport_s : Real = 60.0;
                :>> verificationMethod = "D"; :>> origin = "NEW (AI)";
            }
            requirement <'REQ-OPS-001'> operatorRatio : SystemRequirement {
                doc /* The ROC shall let one operator supervise up to [n_ves] (3) vessels at anchor; any vessel in transit shall be
                       handed to a second operator. Regulatory basis not yet available (finding F-03). */
                attribute nVesselsPerOperator : Integer = 3;
                :>> verificationMethod = "A + D"; :>> origin = "Team (D-18), task 8";
            }
        }

        package SecurityAndData {
            requirement <'REQ-SEC-001'> physicalIntrusion : SystemRequirement {
                doc /* The MASS shall detect unauthorized physical access, alert the ROC within [t] s, and inhibit payload and command functions from onboard interfaces. */
                attribute tIntrusionAlert_s : Real;
                :>> verificationMethod = "D"; :>> origin = "v0.7";
            }
            requirement <'REQ-LOG-001'> missionLog : SystemRequirement {
                doc /* The MASS shall record timestamped mode transitions, C2 events, service state and operator actions, and retain them for post-mission review. */
                :>> verificationMethod = "I + D"; :>> origin = "v0.7";
            }
            requirement <'REQ-PRIV-001'> dataProtection : SystemRequirement {
                doc /* Personal data handled by the MASS and the ROC (camera footage, audio, images of rescued persons, user-traffic
                       and subscriber data) shall be processed in line with the GDPR (EU 2016/679) and Swedish camera surveillance law:
                       (a) only for safety, navigation, rescue and service purposes; (b) cameras set up to avoid identifying people
                       not involved in the mission where possible; (c) encrypted in transit and at rest, accessible only to
                       authorised roles, with every access logged; (d) data not needed for safety or incident investigation deleted
                       after [d_ret] (prov. 30 days); (e) a data protection impact assessment (DPIA) completed before operation, with
                       the owner (Kustbevakningen) as controller and processor agreements with any network partner.
                       MODIFIED 10 Dec 2026 (team review: GDPR compliance). */
                attribute dRetention_days : Real = 30.0;
                :>> verificationMethod = "I + A"; :>> origin = "NEW (AI), modified by team 10 Dec";
            }
        }

        package ComplianceAndTrace {
            requirement <'REQ-TRC-001'> traceability : SystemRequirement {
                doc /* Each compliance- or mission-driving requirement shall be traceable to its source and interpretation, allocated
                       function/component and verification evidence; AI-generated links shall be human reviewed. */
                :>> verificationMethod = "I"; :>> origin = "v0.7";
            }
            requirement <'REQ-REG-001'> spectrumLicence : SystemRequirement {
                doc /* The 5G cell shall transmit only on spectrum authorized by PTS for emergency use. GAP FINDING F-05 (D-32):
                       authorization is assumed to be arranged by PTS and is not investigated in the study. */
                :>> verificationMethod = "I"; :>> origin = "Gap finding F-05, 11 Dec (task 5)";
            }
            requirement <'REQ-REG-002'> exportReady : SystemRequirement {
                doc /* The MASS shall be designed for sale outside Sweden: phase 1 the Nordic countries (Norway, Denmark, Finland),
                       phase 2 the NATO countries in the EU. No requirement shall rely on a Sweden-only solution where a class
                       rule or an international standard can serve. */
                :>> verificationMethod = "I"; :>> origin = "Team 10 Dec (D-33), task 9";
            }
        }


        // NEW 26 Nov 2026 - oil pollution without crew (MARPOL Annex I, regulatory matrix RT-18)
        package Environment {
            requirement <'REQ-ENV-001'> noOilyDischarge : SystemRequirement {
                doc /* The fuel and bilge systems shall contain any diesel leak on board without crew action, alarm the ROC within
                       [t_leak] (prov. 60 s) of detecting oil in a tank space or bilge, and shall have no means to pump oily water overboard. */
                attribute tLeak_s : Real = 60.0;
                :>> verificationMethod = "I + T"; :>> origin = "NEW (sponsor case-study deck)";
            }
        }

        // NEW 24 Nov 2026 (antenna review after sponsor comment; sources IMO SN.1/Circ.271, SN/Circ.227,
        // CESNI Inland AIS guidelines, manufacturer manuals). Distances are provisional - confirm with chosen equipment.
        package Antennas {
            requirement <'REQ-ANT-001'> radarBand : SystemRequirement {
                doc /* The navigation radar shall operate in the X-band (9.2-9.5 GHz). No S-band radar shall be fitted, because
                       S-band (2.9-3.1 GHz) lies next to the 5G service band (3.3-3.8 GHz). */
                :>> verificationMethod = "I"; :>> origin = "NEW (antenna review)";
            }
            requirement <'REQ-ANT-002'> radarBeamClearance : SystemRequirement {
                doc /* No antenna, light or structure shall be inside the radar antenna's vertical beam. Receiving antennas shall be at
                       least [d_beam] (prov. 1 m) from the beam, preferably above it; satellite terminals at least [a_sat] (prov. 15 deg)
                       vertical separation. Blind sectors shall meet IMO SN.1/Circ.271. */
                attribute dBeam_m : Real = 1.0;
                attribute aSat_deg : Real = 15.0;
                :>> verificationMethod = "I + A"; :>> origin = "NEW (antenna review)";
            }
            requirement <'REQ-ANT-003'> vhfAisArrangement : SystemRequirement {
                doc /* The AIS VHF antenna shall be separate from the VHF radiotelephone antenna, mounted on the same vertical axis with
                       at least [d_vert] (prov. 2 m) vertical separation (or at least 10 m apart if on the same level), and at least
                       [d_tx] (prov. 3 m) from, and out of the beam of, the radar and other transmitters. */
                attribute dVert_m : Real = 2.0;
                attribute dTx_m : Real = 3.0;
                :>> verificationMethod = "I"; :>> origin = "NEW (antenna review)";
            }
            requirement <'REQ-ANT-004'> gnssAntennas : SystemRequirement {
                doc /* The MASS shall have two independent GNSS antennas, each with its own cable and receiver (no shared splitter),
                       at least [d_tx] (prov. 3 m) from and out of the beam of high-power transmitters, with clear sky view from
                       5 to 90 deg elevation. The pair may also provide heading. */
                attribute dTx_m : Real = 3.0;
                :>> verificationMethod = "I + A"; :>> origin = "NEW (antenna review)";
            }
            requirement <'REQ-ANT-005'> radar5gCoexistence : SystemRequirement {
                doc /* With radar and all 5G radio units transmitting at full power, the radar shall meet its detection performance
                       (REQ-NAV-001) and the 5G service shall meet its coverage (REQ-MSN-002). Verified by an EMC test on the mast. */
                :>> verificationMethod = "T"; :>> origin = "NEW (antenna review)";
            }
            requirement <'REQ-ANT-006'> antennaDomainSeparation : SystemRequirement {
                doc /* Antennas, cables and RF front ends for vessel safety functions (radar, AIS, VHF, GNSS, C2 radio, C2 satellite)
                       shall not be shared with mission payload functions (5G radio units, mission backhaul). */
                :>> verificationMethod = "I"; :>> origin = "NEW (antenna review; derives from REQ-C2-001)";
            }
            requirement <'REQ-ANT-007'> lightArcsClear : SystemRequirement {
                doc /* No antenna or mast equipment shall obstruct the arcs of visibility of navigation lights required by COLREG Annex I. */
                :>> verificationMethod = "I"; :>> origin = "NEW (antenna review)";
            }
        }

        // NEW 26 Nov 2026 - swappable mission modules (D-28); rescue module sized for max 8 persons (D-27)
        package Modules {
            requirement <'REQ-MOD-001'> moduleInterface : SystemRequirement {
                doc /* The MASS shall provide one deck slot for a swappable mission module with standard lifting and
                       sea-fastening points, power, data and a remote-controlled release, so a module can be fitted or removed in port. */
                :>> verificationMethod = "I + D"; :>> origin = "NEW (team idea 26 Nov)";
            }
            requirement <'REQ-MOD-002'> rescueModule : SystemRequirement {
                doc /* The rescue module shall seat at most [n_max] (8) rescued persons (räddade nödställda: carried only until
                       handover to a rescue unit, not passengers, D-29), carry its own life-saving equipment, heating and
                       intercom to the ROC, and stay afloat and upright if the vessel capsizes or is holed. Own safety case required. */
                attribute nPersonsMax : Integer = 8;
                :>> verificationMethod = "A + T"; :>> origin = "NEW (team idea 26 Nov; regulatory gap)";
            }
        }

        // ---- Derivation: requirement <- operational need -------------
        dependency from Mission::'REQ-MSN-001' to 'ON-01';
        dependency from Mission::'REQ-MSN-002' to 'ON-02';
        dependency from Mission::'REQ-MSN-003' to 'ON-03';
        dependency from Mission::'REQ-MSN-004' to 'ON-03';
        dependency from Mission::'REQ-MSN-005' to 'ON-04';
        dependency from Mission::'REQ-MSN-006' to 'ON-03', 'ON-04';
        dependency from Mission::'REQ-MSN-007' to 'ON-01', 'ON-03';
        dependency from CommandAndControl::'REQ-C2-001' to 'ON-07';
        dependency from CommandAndControl::'REQ-C2-002' to 'ON-06', 'ON-07';
        dependency from CommandAndControl::'REQ-C2-003' to 'ON-07';
        dependency from OperatingEnvelope::'REQ-ODD-001' to 'ON-05', 'ON-11';
        dependency from OperatingEnvelope::'REQ-ODD-002' to 'ON-11';
        dependency from FallbackAndSignals::'REQ-FB-001' to 'ON-06';
        dependency from FallbackAndSignals::'REQ-COL-001' to 'ON-05', 'ON-06';
        dependency from FallbackAndSignals::'REQ-SIG-001' to 'ON-05';
        dependency from Navigation::'REQ-NAV-001' to 'ON-05';
        dependency from Navigation::'REQ-NAV-002' to 'ON-05';
        dependency from Navigation::'REQ-NAV-003' to 'ON-05';
        dependency from Navigation::'REQ-NAV-004' to 'ON-05';
        dependency from Navigation::'REQ-AIS-001' to 'ON-05', 'ON-06';
        dependency from FallbackAndSignals::'REQ-COL-002' to 'ON-05', 'ON-06';
        dependency from Environment::'REQ-ENV-001' to 'ON-09';
        dependency from StationKeeping::'REQ-STN-001' to 'ON-03';
        dependency from StationKeeping::'REQ-ANC-001' to 'ON-06';
        dependency from StationKeeping::'REQ-ANC-002' to 'ON-06';
        dependency from StationKeeping::'REQ-ANC-003' to 'ON-05', 'ON-11';
        dependency from Power::'REQ-PWR-001' to 'ON-09';
        dependency from Power::'REQ-PWR-002' to 'ON-09';
        dependency from OperatorAndService::'REQ-HMI-001' to 'ON-08';
        dependency from OperatorAndService::'REQ-HMI-002' to 'ON-08';
        dependency from OperatorAndService::'REQ-SVC-001' to 'ON-08';
        dependency from SecurityAndData::'REQ-SEC-001' to 'ON-10';
        dependency from SecurityAndData::'REQ-LOG-001' to 'ON-12';
        dependency from SecurityAndData::'REQ-PRIV-001' to 'ON-12';
        dependency from ComplianceAndTrace::'REQ-TRC-001' to 'ON-12';
        dependency from ComplianceAndTrace::'REQ-REG-001' to 'ON-01', 'ON-02';
        dependency from Antennas::'REQ-ANT-001' to 'ON-05', 'ON-03';
        dependency from Antennas::'REQ-ANT-002' to 'ON-05';
        dependency from Antennas::'REQ-ANT-003' to 'ON-05', 'ON-06';
        dependency from Antennas::'REQ-ANT-004' to 'ON-05';
        dependency from Antennas::'REQ-ANT-005' to 'ON-02', 'ON-05';
        dependency from Antennas::'REQ-ANT-006' to 'ON-07';
        dependency from Antennas::'REQ-ANT-007' to 'ON-05';
        dependency from Antennas::'REQ-ANT-006' to CommandAndControl::'REQ-C2-001';
        dependency from Antennas::'REQ-ANT-005' to Navigation::'REQ-NAV-001', Mission::'REQ-MSN-002';
        dependency from Navigation::'REQ-AIS-001' to FallbackAndSignals::'REQ-COL-001', Navigation::'REQ-NAV-002';
        dependency from FallbackAndSignals::'REQ-COL-001' to FallbackAndSignals::'REQ-FB-001';
        dependency from Environment::'REQ-ENV-001' to Regulations::'RT-18';
        dependency from Modules::'REQ-MOD-001' to 'ON-13';
        dependency from Modules::'REQ-MOD-002' to 'ON-13';
        dependency from FallbackAndSignals::'REQ-FB-002' to 'ON-06';
        dependency from FallbackAndSignals::'REQ-ESTOP-001' to 'ON-06';
        dependency from OperatorAndService::'REQ-OPS-001' to 'ON-08';
        // REQ-REG-002 is a market requirement (D-33) with no operational need.
    }

    // -----------------------------------------------------------------
    // 3. FUNCTIONAL VIEW
    //    3a. Function definitions F-01..F-22 (System_Definition_v0.1 + 10 Dec)
    //    3b. Functional breakdown (8 groups)
    //    3c. Functional flow for scenario S2 (loss of all C2)
    // -----------------------------------------------------------------
    package Functions {
        // 3a ---------------------------------------------------------
        action def <'F-01'> PlanAndAuthorizeMission;
        action def <'F-02'> SuperviseAndControlRemotely;
        action def <'F-03'> Navigate;
        action def <'F-04'> DeterminePositionAndIntegrity;
        action def <'F-05'> PerceiveSurroundings;
        action def <'F-06'> AvoidCollision;
        action def <'F-07'> PropelAndSteer;
        action def <'F-08'> KeepStation;
        action def <'F-09'> ExchangeC2Data;
        action def <'F-10'> MonitorC2Links;
        action def <'F-11'> ManageModesAndODD;
        action def <'F-12'> SelectAndEnterMRC;
        action def <'F-13'> SignalVesselStatus;
        action def <'F-14'> Provide5GRadioAccess;
        action def <'F-15'> ProvideCoreAndLocalServices;
        action def <'F-16'> ProvideBackhaul;
        action def <'F-17'> IsolateMissionNetwork;
        action def <'F-18'> ManagePowerAndShedLoads;
        action def <'F-19'> MonitorHealthAndSecurity;
        action def <'F-20'> RecordMissionData;
        // NEW 10 Dec 2026 (task 12): functions for the swappable module (D-28) and the rescue module (D-27, D-29)
        action def <'F-21'> HandleMissionModule { doc /* Detect, lock, power and connect a fitted module; release it on command from the ROC. */ }
        action def <'F-22'> ShelterRescuedPersons { doc /* Keep up to 8 rescued persons sheltered, warm and in contact with the ROC until handover. */ }

        // 3b ---------------------------------------------------------
        action def RestoreEmergencyConnectivity {
            doc /* Top-level function of USV-01: the mission seen as one action, broken into eight groups (supportSecondaryMission added 10 Dec). */
            action operate {
                action planAndAuthorize : PlanAndAuthorizeMission;
                action superviseRemotely : SuperviseAndControlRemotely;
            }
            action moveSafely {
                action navigate : Navigate;
                action determinePosition : DeterminePositionAndIntegrity;
                action perceive : PerceiveSurroundings;
                action avoidCollision : AvoidCollision;
                action propelAndSteer : PropelAndSteer;
            }
            action stayOnStation {
                action keepStation : KeepStation;
            }
            action stayInControl {
                action exchangeC2 : ExchangeC2Data;
                action monitorC2 : MonitorC2Links;
                action manageModes : ManageModesAndODD;
                action enterMRC : SelectAndEnterMRC;
                action signalStatus : SignalVesselStatus;
            }
            action serveUsers {
                action radioAccess : Provide5GRadioAccess;
                action coreServices : ProvideCoreAndLocalServices;
                action backhaul : ProvideBackhaul;
            }
            action protect {
                action isolate : IsolateMissionNetwork;
                action monitorHealth : MonitorHealthAndSecurity;
                action record : RecordMissionData;
            }
            action sustain {
                action power : ManagePowerAndShedLoads;
            }
            action supportSecondaryMission {
                action handleModule : HandleMissionModule;
                action shelter : ShelterRescuedPersons;
            }
        }

        // 3c ---------------------------------------------------------
        attribute def LinkState {
            attribute pathA_cellularOK : Boolean;
            attribute pathB_satelliteOK : Boolean;
            attribute pathC_losRadioOK : Boolean;
        }

        action def RespondToLossOfAllC2 {
            doc /* Scenario S2 functional flow. Timings confirmed by the team (D-23): path lost 3 s, switch 5 s, M4 10 s, MRC-1 30 s,
               escalate 120 s from total C2 loss. The 5G service runs in parallel and is not affected. */
            in attribute links : LinkState;
            in attribute linksRestored : LinkState;
            in attribute anchoringAllowed : Boolean;

            first start;
            then action detectPathLoss : MonitorC2Links;           // heartbeat silent 3 s on the active path
            then decide checkPaths;
                if links.pathA_cellularOK or links.pathB_satelliteOK or links.pathC_losRadioOK then switchPath;
                else retryAll;

            action switchPath : ExchangeC2Data;                     // next path within 5 s, alert ROC
            then action continueOnOtherPath : SuperviseAndControlRemotely;  // vessel stays in its mode
            then done;

            action retryAll : ManageModesAndODD;                     // all paths lost: M4 Degraded at 10 s, all paths retried
            then enterHold;

            action enterHold : SelectAndEnterMRC;                   // MRC-1 Hold within 30 s of total loss
            then action signalNUC : SignalVesselStatus;             // NUC lights/shapes + AIS 'not under command'
            then action logEvent : RecordMissionData;
            then decide checkRestored;
                if linksRestored.pathA_cellularOK or linksRestored.pathB_satelliteOK or linksRestored.pathC_losRadioOK then resumeMerge;
                else escalate;

            action escalate : SelectAndEnterMRC;                    // after 120 s from total C2 loss: MRC-2 Anchor (D-36), else MRC-3 Return
            then decide anchorOrReturn;
                if anchoringAllowed then anchor;
                else returnToBase;
            action anchor : KeepStation;
            then action signalAtAnchor : SignalVesselStatus;
            then action waitC2AfterAnchor : MonitorC2Links;
            then resumeMerge;
            action returnToBase : Navigate;
            then action waitC2AfterReturn : MonitorC2Links;
            then resumeMerge;

            merge resumeMerge;
            then action resume : SuperviseAndControlRemotely;       // operator reviews and releases (REQ-FB-002), back to M3
            then done;
        }
    }

    // -----------------------------------------------------------------
    // 4. STATES
    //    4a. Vessel operating modes M0..M6 with MRC sub-states (T-01..T-12)
    //    4b. 5G service and backhaul ladder (NEW)
    // -----------------------------------------------------------------
    package States {
        // Signals (triggers)
        attribute def StartMission;
        attribute def HandOverToAutonomy;
        attribute def ArrivedOnStation;
        attribute def AllC2Silent10s;      // all three paths silent 10 s (single path losses are handled inside F-09/F-10)
        attribute def AllC2Silent30s;
        attribute def NoC2For120s;         // 120 s elapsed from total loss of all external C2 (REQ-FB-001)
        attribute def C2Restored;
        attribute def GnssIntegrityLost;
        attribute def GnssRestored;
        attribute def WeatherBeyondEnvelope;
        attribute def EnergyAtReturnReserve;
        attribute def PropulsionOrSteeringFailure;
        attribute def MissionEnded;
        attribute def TakeOver;
        attribute def AnchorFailed;
        attribute def RecoveryComplete;

        // 4a ---------------------------------------------------------
        state def OperatingModes {
            attribute preDepartureOK : Boolean;
            attribute anchoringAllowed : Boolean;
            attribute operatorConfirms : Boolean;
            attribute onStation : Boolean;
            attribute returnForced : Boolean;

            entry; then M0_Safe;

            state <M0> M0_Safe;
            state <M1> M1_RemoteDirect;
            state <M2> M2_SupervisedAutonomy;
            state <M3> M3_MissionAutonomy;
            state <M4> M4_Degraded;
            state <M5> M5_Fallback {
                entry; then MRC1_Hold;
                state <MRC1> MRC1_Hold;
                state <MRC2> MRC2_Anchor;
                state <MRC3> MRC3_Return;

                transition T06a first MRC1_Hold accept : NoC2For120s if anchoringAllowed then MRC2_Anchor;
                transition T06b first MRC1_Hold accept : NoC2For120s if not anchoringAllowed then MRC3_Return;
                transition T06c first MRC2_Anchor accept : AnchorFailed then MRC3_Return;
            }
            state <M6> M6_Contingency {
                entry; then MRC2_AnchorContingency;
                state <MRC2c> MRC2_AnchorContingency;
                state <MRC4> MRC4_Drift;
                transition first MRC2_AnchorContingency accept : AnchorFailed then MRC4_Drift;
            }

            transition T01 first M0_Safe accept : StartMission if preDepartureOK then M1_RemoteDirect;
            transition T02 first M1_RemoteDirect accept : HandOverToAutonomy then M2_SupervisedAutonomy;
            transition T02b first M2_SupervisedAutonomy accept : TakeOver then M1_RemoteDirect;
            transition T02c first M3_MissionAutonomy accept : TakeOver then M1_RemoteDirect;
            transition T02d first M4_Degraded accept : TakeOver then M1_RemoteDirect;
            transition T02e first M5_Fallback.MRC3_Return accept : TakeOver then M1_RemoteDirect;
            transition T03 first M2_SupervisedAutonomy accept : ArrivedOnStation then M3_MissionAutonomy;
            transition T04a first M1_RemoteDirect accept : AllC2Silent10s then M4_Degraded;
            transition T04b first M2_SupervisedAutonomy accept : AllC2Silent10s then M4_Degraded;
            transition T04 first M3_MissionAutonomy accept : AllC2Silent10s then M4_Degraded;
            transition T05a first M3_MissionAutonomy accept : AllC2Silent30s then M5_Fallback;
            transition T05b first M4_Degraded accept : AllC2Silent30s then M5_Fallback;
            transition T05c first M1_RemoteDirect accept : AllC2Silent30s then M5_Fallback;
            transition T05d first M2_SupervisedAutonomy accept : AllC2Silent30s then M5_Fallback;
            transition T07a first M4_Degraded accept : C2Restored if operatorConfirms then M3_MissionAutonomy;
            transition T07b first M5_Fallback accept : C2Restored if operatorConfirms and not returnForced then M3_MissionAutonomy;
            transition T08a first M2_SupervisedAutonomy accept : GnssIntegrityLost then M4_Degraded;
            transition T08b first M3_MissionAutonomy accept : GnssIntegrityLost then M4_Degraded;
            transition T08c first M4_Degraded accept : GnssRestored if operatorConfirms and not onStation then M2_SupervisedAutonomy;
            transition T08d first M4_Degraded accept : GnssRestored if operatorConfirms and onStation then M3_MissionAutonomy;
            transition T09 first M3_MissionAutonomy accept : WeatherBeyondEnvelope then M5_Fallback.MRC3_Return;
            transition T09b first M2_SupervisedAutonomy accept : WeatherBeyondEnvelope then M5_Fallback.MRC3_Return;
            transition T09c first M4_Degraded accept : WeatherBeyondEnvelope then M5_Fallback.MRC3_Return;
            transition T10 first M3_MissionAutonomy accept : EnergyAtReturnReserve then M5_Fallback.MRC3_Return;
            transition T10b first M2_SupervisedAutonomy accept : EnergyAtReturnReserve then M5_Fallback.MRC3_Return;
            transition T10c first M4_Degraded accept : EnergyAtReturnReserve then M5_Fallback.MRC3_Return;
            transition T11a first M2_SupervisedAutonomy accept : PropulsionOrSteeringFailure then M6_Contingency;
            transition T11b first M3_MissionAutonomy accept : PropulsionOrSteeringFailure then M6_Contingency;
            transition T12 first M1_RemoteDirect accept : MissionEnded then M0_Safe;
            transition T13 first M6_Contingency accept : RecoveryComplete then M0_Safe;
        }

        // 4b ---------------------------------------------------------
        attribute def PayloadAuthorized;
        attribute def CellUp;
        attribute def ActivePathFailed;
        attribute def BetterPathAvailable;
        attribute def NoPathAvailable;
        attribute def PathRestored;
        attribute def PayloadShed;        // power shedding (REQ-PWR-001) or cyber isolation (A6)
        attribute def PayloadDeactivated;

        state def ServiceAndBackhaul {
            doc /* Independent of the vessel mode: a service failure never changes the vessel mode by itself.
                   Backhaul ladder (fixed 11 Dec, task 3): LEO satellite -> shore radio link -> local only. */
            attribute leoSatAvailable : Boolean;

            entry; then Off;

            state Off;
            state Starting;
            state Active {
                entry; then LeoSat;
                state LeoSat    { doc /* LEO satellite backhaul. Must not share service or terminal with C2 path B (REQ-C2-003). */ }
                state ShoreLink { doc /* Line-of-sight radio link to a shore mobile site, where one is in reach. */ }
                transition first LeoSat accept : ActivePathFailed then ShoreLink;
                transition first ShoreLink accept : BetterPathAvailable then LeoSat;
            }
            state DegradedLocalOnly { doc /* Users on scene reach each other via the onboard core (REQ-MSN-005). */ }

            transition S01 first Off accept : PayloadAuthorized then Starting;
            transition S02 first Starting accept : CellUp then Active;
            transition S03 first Active accept : NoPathAvailable then DegradedLocalOnly;
            transition S04a first DegradedLocalOnly accept : PathRestored if leoSatAvailable then Active;
            transition S04b first DegradedLocalOnly accept : PathRestored if not leoSatAvailable then Active.ShoreLink;
            transition S05 first Active accept : PayloadShed then Off;
            transition S06 first DegradedLocalOnly accept : PayloadShed then Off;
            transition S07 first Active accept : PayloadDeactivated then Off;
            transition S08 first DegradedLocalOnly accept : PayloadDeactivated then Off;
            transition S09 first Starting accept : PayloadDeactivated then Off;
            transition S10 first Starting accept : PayloadShed then Off;
        }
    }

    // -----------------------------------------------------------------
    // 5. THE SYSTEM AND REQUIREMENT SATISFACTION (allocation of requirements to functions)
    // -----------------------------------------------------------------
    part def USV01 {
        doc /* Uncrewed surface vessel of 23.9 m (just under the 24 m threshold, D-26) with a separate 5G mission payload,
               a slot for a swappable mission module, supervised from a shore ROC. */
        attribute lengthOverall_m : Real = 23.9;
        attribute displacementBase_t : Real = 40.0;   // provisional, excl. propulsion and energy system (Energy Use Case v0.3)
        // Parametric simulation placeholders (to be locked by Energy Use Case & RF budget studies):
        attribute transitSpeed_kts : Real;
        attribute usableEnergy_kWh : Real;
        attribute pPropulsionTransit_kW : Real;
        attribute pStationKeepDP_kW : Real;
        attribute pSafetyHotel_kW : Real;
        attribute pPayload5G_kW : Real;
        exhibit state modes : States::OperatingModes;
        exhibit state service : States::ServiceAndBackhaul;
        perform action mission : Functions::RestoreEmergencyConnectivity;
    }

    part usv01 : USV01;

    // Satisfy relations: which function satisfies which requirement (Requirements v0.2 'Allocated to')
    satisfy Requirements::Mission::'REQ-MSN-001' by usv01.mission.operate.planAndAuthorize;
    satisfy Requirements::Mission::'REQ-MSN-002' by usv01.mission.serveUsers.radioAccess;
    satisfy Requirements::Mission::'REQ-MSN-003' by usv01.mission.serveUsers;
    satisfy Requirements::Mission::'REQ-MSN-004' by usv01.mission.sustain.power;
    satisfy Requirements::Mission::'REQ-MSN-005' by usv01.mission.serveUsers.coreServices;
    satisfy Requirements::Mission::'REQ-MSN-006' by usv01.mission.serveUsers.backhaul;
    satisfy Requirements::Mission::'REQ-MSN-007' by usv01.mission.serveUsers;
    satisfy Requirements::Modules::'REQ-MOD-001' by usv01.mission.supportSecondaryMission.handleModule;
    satisfy Requirements::Modules::'REQ-MOD-002' by usv01.mission.supportSecondaryMission.shelter;
    satisfy Requirements::CommandAndControl::'REQ-C2-001' by usv01.mission.protect.isolate;
    satisfy Requirements::CommandAndControl::'REQ-C2-002' by usv01.mission.stayInControl.exchangeC2;
    satisfy Requirements::CommandAndControl::'REQ-C2-002' by usv01.mission.stayInControl.monitorC2;
    satisfy Requirements::CommandAndControl::'REQ-C2-003' by usv01.mission.stayInControl.exchangeC2;
    satisfy Requirements::OperatingEnvelope::'REQ-ODD-001' by usv01.mission.stayInControl.manageModes;
    satisfy Requirements::OperatingEnvelope::'REQ-ODD-002' by usv01.mission.operate.planAndAuthorize;
    satisfy Requirements::FallbackAndSignals::'REQ-FB-001' by usv01.mission.stayInControl.enterMRC;
    satisfy Requirements::FallbackAndSignals::'REQ-COL-001' by usv01.mission.stayInControl.signalStatus;
    satisfy Requirements::FallbackAndSignals::'REQ-SIG-001' by usv01.mission.stayInControl.signalStatus;
    satisfy Requirements::Navigation::'REQ-NAV-001' by usv01.mission.moveSafely.avoidCollision;
    satisfy Requirements::Navigation::'REQ-NAV-001' by usv01.mission.moveSafely.perceive;
    satisfy Requirements::Navigation::'REQ-NAV-002' by usv01.mission.moveSafely.determinePosition;
    satisfy Requirements::Navigation::'REQ-NAV-002' by usv01.mission.moveSafely.navigate;
    satisfy Requirements::Navigation::'REQ-NAV-003' by usv01.mission.moveSafely.avoidCollision;
    satisfy Requirements::Navigation::'REQ-NAV-003' by usv01.mission.moveSafely.perceive;
    satisfy Requirements::Navigation::'REQ-NAV-004' by usv01.mission.moveSafely.avoidCollision;
    satisfy Requirements::Navigation::'REQ-NAV-004' by usv01.mission.moveSafely.perceive;
    satisfy Requirements::Navigation::'REQ-AIS-001' by usv01.mission.stayInControl.signalStatus;
    satisfy Requirements::Navigation::'REQ-AIS-001' by usv01.mission.moveSafely.avoidCollision;
    satisfy Requirements::FallbackAndSignals::'REQ-COL-002' by usv01.mission.stayInControl.signalStatus;
    satisfy Requirements::Environment::'REQ-ENV-001' by usv01.mission.protect.monitorHealth;
    satisfy Requirements::StationKeeping::'REQ-STN-001' by usv01.mission.stayOnStation.keepStation;
    satisfy Requirements::StationKeeping::'REQ-STN-001' by usv01.mission.moveSafely.propelAndSteer;
    satisfy Requirements::StationKeeping::'REQ-ANC-001' by usv01.mission.stayOnStation.keepStation;
    satisfy Requirements::StationKeeping::'REQ-ANC-002' by usv01.mission.stayOnStation.keepStation;
    satisfy Requirements::StationKeeping::'REQ-ANC-003' by usv01.mission.operate.planAndAuthorize;
    satisfy Requirements::Power::'REQ-PWR-001' by usv01.mission.sustain.power;
    satisfy Requirements::Power::'REQ-PWR-002' by usv01.mission.sustain.power;
    satisfy Requirements::OperatorAndService::'REQ-HMI-001' by usv01.mission.operate.superviseRemotely;
    satisfy Requirements::OperatorAndService::'REQ-HMI-002' by usv01.mission.operate.superviseRemotely;
    satisfy Requirements::OperatorAndService::'REQ-SVC-001' by usv01.mission.serveUsers.coreServices;
    satisfy Requirements::SecurityAndData::'REQ-SEC-001' by usv01.mission.protect.monitorHealth;
    satisfy Requirements::SecurityAndData::'REQ-LOG-001' by usv01.mission.protect.record;
    satisfy Requirements::SecurityAndData::'REQ-PRIV-001' by usv01.mission.protect.record;
    satisfy Requirements::Antennas::'REQ-ANT-001' by usv01.mission.moveSafely.avoidCollision;
    satisfy Requirements::Antennas::'REQ-ANT-002' by usv01.mission.moveSafely.avoidCollision;
    satisfy Requirements::Antennas::'REQ-ANT-003' by usv01.mission.stayInControl.signalStatus;
    satisfy Requirements::Antennas::'REQ-ANT-004' by usv01.mission.moveSafely.determinePosition;
    satisfy Requirements::Antennas::'REQ-ANT-005' by usv01.mission.serveUsers.radioAccess;
    satisfy Requirements::Antennas::'REQ-ANT-006' by usv01.mission.protect.isolate;
    satisfy Requirements::Antennas::'REQ-ANT-007' by usv01.mission.stayInControl.signalStatus;
    satisfy Requirements::FallbackAndSignals::'REQ-FB-002' by usv01.mission.stayInControl.manageModes;
    satisfy Requirements::FallbackAndSignals::'REQ-ESTOP-001' by usv01.mission.stayInControl.enterMRC;
    satisfy Requirements::FallbackAndSignals::'REQ-ESTOP-001' by usv01.mission.moveSafely.propelAndSteer;
    satisfy Requirements::OperatorAndService::'REQ-OPS-001' by usv01.mission.operate.superviseRemotely;
    satisfy Requirements::ComplianceAndTrace::'REQ-REG-001' by usv01.mission.serveUsers.radioAccess;
    // REQ-TRC-001 is a process requirement (no function). REQ-REG-002 is a market requirement (no function).

    // ------------------------------------------------------------------
    // Verification cases (added 11 Dec 2026) from the team web demonstrator
    // (demonstrator2: model-data.js and sim-engine.js). Each case is run in
    // the scripted replay; it passes when the mission log shows the criterion.
    // Evidence for all cases is the mission log (REQ-LOG-001).
    // ------------------------------------------------------------------
    package Verification {
        private import Requirements::*;

        verification def DemonstratorCase {
            doc /* A verification case run in the team web demonstrator (scripted replay of S1/S2). */
            subject vesselUnderTest : USV01;
            attribute method : String = "D";
            attribute evidence : String = "Demonstrator mission log (REQ-LOG-001)";
        }

        verification def <'VC-C3'> fallbackTiming :> DemonstratorCase {
            doc /* S2 demo, fallback timing. Pass criterion: The mission log shows each lost path detected within 3 s and switched within 5 s, M4 Degraded at 10 s, MRC-1 Hold within 30 s and MRC-2 Anchor or MRC-3 Return at 120 s after loss of all external C2. Link: Trace chain C3; transitions T04, T05a, T05b, T06a, T06b. */
            objective {
                verify Requirements::FallbackAndSignals::'REQ-FB-001';
                verify Requirements::FallbackAndSignals::'REQ-FB-002';
                verify Requirements::CommandAndControl::'REQ-C2-002';
            }
        }
        verification def <'VC-C1'> colregStatusSignals :> DemonstratorCase {
            doc /* S2 demo, COLREG not-under-command and anchor signals. Pass criterion: Not-under-command lights, powered shapes and AIS status "not under command" within 30 s; at-anchor signals and AIS "at anchor" on entering MRC-2. Link: Trace chain C1. */
            objective {
                verify Requirements::FallbackAndSignals::'REQ-COL-001';
                verify Requirements::FallbackAndSignals::'REQ-SIG-001';
            }
        }
        verification def <'VC-BH'> backhaulFailover :> DemonstratorCase {
            doc /* Backhaul failover demo. Pass criterion: Cutting the active backhaul path switches to the next rung of the ladder within 60 s; with no path left the service enters Degraded (local only). Link: Backhaul ladder. */
            objective {
                verify Requirements::Mission::'REQ-MSN-006';
                verify Requirements::Mission::'REQ-MSN-005';
            }
        }
        verification def <'VC-ISO'> domainIsolation :> DemonstratorCase {
            doc /* Domain isolation. Pass criterion: Loss of all C2 leaves the 5G service Active; loss of backhaul or a cyber isolation of the payload never changes the vessel mode. Link: Trace chain C5. */
            objective {
                verify Requirements::CommandAndControl::'REQ-C2-001';
                verify Requirements::Antennas::'REQ-ANT-006';
            }
        }
        verification def <'VC-ODD'> departureGateAndOddExcursion :> DemonstratorCase {
            doc /* Departure gate and operating-envelope excursion. Pass criterion: The ROC blocks departure above sea state 4; sea state above 4 on station triggers T09 to M5_Fallback.MRC3_Return. Link: Transition T09. */
            objective {
                verify Requirements::OperatingEnvelope::'REQ-ODD-001';
                verify Requirements::OperatingEnvelope::'REQ-ODD-002';
            }
        }
        verification def <'VC-PWR'> loadSheddingAndReturnReserve :> DemonstratorCase {
            doc /* Load shedding and return reserve. Pass criterion: The power system sheds the payload before safety loads; reaching the 20 % reserve initiates M5_Fallback.MRC3_Return. Link: Transition T10. */
            objective {
                verify Requirements::Power::'REQ-PWR-001';
                verify Requirements::Power::'REQ-PWR-002';
            }
        }

        // Validation use-case verification cases (UC-VAL-01)
        verification def SimulationCase {
            doc /* End-to-end physics and state-machine validation case (UC-VAL-01). */
            subject vesselUnderTest : USV01;
            attribute method : String = "A + D";
            attribute evidence : String = "UC-VAL-01 simulation log & oracle report (REQ-LOG-001)";
        }
        verification def <'VC-MSN'> missionDeploymentAndCapacity :> SimulationCase {
            doc /* Pass criterion: 30 nm deployment and 5G startup within 4 h; 48 h endurance with >= 20% return reserve; >= 95% service availability; 50 responder + 500 resident UEs over 50/10 Mbps backhaul. */
            objective {
                verify Requirements::Mission::'REQ-MSN-001';
                verify Requirements::Mission::'REQ-MSN-002';
                verify Requirements::Mission::'REQ-MSN-003';
                verify Requirements::Mission::'REQ-MSN-004';
                verify Requirements::Mission::'REQ-MSN-007';
            }
        }
        verification def <'VC-NAV'> navigationAndLookout :> SimulationCase {
            doc /* Pass criterion: 2 nm track & COLREG avoidance, 0.5 nm non-AIS kayak detection in SS<=3, GNSS loss detection <= 10 s with INS/radar continuity, acoustic relay <= 2 s, Class A AIS status updates. */
            objective {
                verify Requirements::Navigation::'REQ-NAV-001';
                verify Requirements::Navigation::'REQ-NAV-002';
                verify Requirements::Navigation::'REQ-NAV-003';
                verify Requirements::Navigation::'REQ-NAV-004';
                verify Requirements::Navigation::'REQ-AIS-001';
            }
        }
        verification def <'VC-STN'> stationKeepingAndAnchoring :> SimulationCase {
            doc /* Pass criterion: Lawful anchorage <= 30 m outside ban zones (RT-20), drag alert <= 60 s at 30 m, emergency anchor release with logged drop position on >15 min stuck anchor, fallback to secondary site or 50 m DP. */
            objective {
                verify Requirements::StationKeeping::'REQ-STN-001';
                verify Requirements::StationKeeping::'REQ-ANC-001';
                verify Requirements::StationKeeping::'REQ-ANC-002';
                verify Requirements::StationKeeping::'REQ-ANC-003';
            }
        }
        verification def <'VC-OPS'> operatorHmiAndMissionLog :> SimulationCase {
            doc /* Pass criterion: Timestamped log of all mode transitions, C2/service events and operator actions; periodic service reports <= 60 s; hard-wired E-stop independent of software/C2. */
            objective {
                verify Requirements::FallbackAndSignals::'REQ-ESTOP-001';
                verify Requirements::OperatorAndService::'REQ-SVC-001';
                verify Requirements::SecurityAndData::'REQ-LOG-001';
            }
        }

        // One usage of each case, run against usv01.
        verification 'VC-C3 run' : fallbackTiming { subject :>> vesselUnderTest = usv01; }
        verification 'VC-C1 run' : colregStatusSignals { subject :>> vesselUnderTest = usv01; }
        verification 'VC-BH run' : backhaulFailover { subject :>> vesselUnderTest = usv01; }
        verification 'VC-ISO run' : domainIsolation { subject :>> vesselUnderTest = usv01; }
        verification 'VC-ODD run' : departureGateAndOddExcursion { subject :>> vesselUnderTest = usv01; }
        verification 'VC-PWR run' : loadSheddingAndReturnReserve { subject :>> vesselUnderTest = usv01; }
        verification 'VC-MSN run' : missionDeploymentAndCapacity { subject :>> vesselUnderTest = usv01; }
        verification 'VC-NAV run' : navigationAndLookout { subject :>> vesselUnderTest = usv01; }
        verification 'VC-STN run' : stationKeepingAndAnchoring { subject :>> vesselUnderTest = usv01; }
        verification 'VC-OPS run' : operatorHmiAndMissionLog { subject :>> vesselUnderTest = usv01; }
    }
}
