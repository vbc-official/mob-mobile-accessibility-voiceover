import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
  "id": "094",
  "slug": "mob-mobile-accessibility-voiceover",
  "title": "Mobile Accessibility Audits for VoiceOver, TalkBack, and Dynamic Type",
  "description": "Audits and remediates mobile apps for iOS VoiceOver, Android TalkBack, Dynamic Type/font scaling, color contrast, and touch-target accessibility compliance.",
  "category": "Mobile, Desktop & Extensions",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Platform & Framework",
      "detail": "iOS UIKit/SwiftUI, Android Views/Compose, React Native, or Flutter."
    },
    {
      "field": "Compliance Target",
      "detail": "WCAG 2.1/2.2 AA, ADA/EAA deadlines, or internal accessibility rubric."
    },
    {
      "field": "Critical User Flows",
      "detail": "Onboarding, auth, search, forms, checkout, and media controls."
    },
    {
      "field": "Assistive Tech Scope",
      "detail": "VoiceOver, TalkBack, Switch Control, Dynamic Type, and Reduce Motion."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Run Automated Accessibility Scanners",
      "actions": [
        "Inspect screens using Xcode Accessibility Inspector, Android Accessibility Scanner, and lint checks.",
        "Flag missing labels, insufficient contrast (< 4.5:1 normal text, < 3:1 large text), and small touch targets."
      ]
    },
    {
      "stepTitle": "Fix Labels, Roles, States, and Grouping",
      "actions": [
        "Add accessibilityLabel/contentDescription to icon-only buttons and mark decorative images hidden.",
        "Set proper semantic roles (button, header, tab, switch) and state values (selected, checked, disabled)."
      ]
    },
    {
      "stepTitle": "Enforce Dynamic Type and Flexible Layouts",
      "actions": [
        "Replace fixed pixel heights on text containers with minHeight and vertical wrap/scroll support.",
        "Test all critical screens at XXL / 200% system font size to ensure zero clipped buttons or overlapping labels."
      ]
    },
    {
      "stepTitle": "Manage Focus Order, Live Regions, and Motion",
      "actions": [
        "Move screen-reader focus to newly opened dialogs/errors and restore focus on dismissal.",
        "Announce async status updates via live regions and respect Reduce Motion / animator duration scale."
      ]
    },
    {
      "stepTitle": "Perform Real Screen-Reader Walkthroughs",
      "actions": [
        "Navigate end-to-end flows eyes-free on physical devices with VoiceOver (iOS) and TalkBack (Android).",
        "Verify custom sliders, date pickers, and swipe-to-delete actions have accessible alternatives."
      ]
    }
  ],
  "rules": [
    "Minimum touch target size: 44x44 pt on iOS, 48x48 dp on Android (WCAG 2.2 minimum 24x24 CSS px).",
    "Color contrast: >= 4.5:1 for normal text, >= 3.0:1 for large text (>= 18pt / 14pt bold) and UI icons.",
    "Do not include the word 'button' in accessibilityLabel; the OS announces the role automatically."
  ],
  "pitfalls": [
    "Using numberOfLines = 1 on buttons or headers, causing essential labels to truncate to '...' at large font sizes.",
    "Leaving background screen elements focusable by VoiceOver/TalkBack behind a custom modal overlay.",
    "Relying solely on color (red/green) to convey form validation errors or status badges."
  ],
  "checklist": [
    "Accessibility audit report covering labels, contrast, touch targets, and focus order.",
    "Remediated semantic roles, grouped list cards, and modal focus trapping.",
    "Verified 200% Dynamic Type / font-scale layout pass with zero truncation.",
    "Sign-off from physical VoiceOver and TalkBack end-to-end walkthroughs."
  ]
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
