const PRIVACY_CONSENT_KEY = "privacy_consent_accepted_v1";

export function hasAcceptedPrivacyConsent(): boolean {
  try {
    return wx.getStorageSync(PRIVACY_CONSENT_KEY) === true;
  } catch {
    return false;
  }
}

export function markPrivacyConsentAccepted(): void {
  wx.setStorageSync(PRIVACY_CONSENT_KEY, true);
}
