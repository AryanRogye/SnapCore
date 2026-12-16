//
//  CMSampleBuffer+attachDisplayImmediatelyFlag.swift
//  SnapCore
//
//  Created by Aryan Rogye on 12/16/26.
//

import CoreMedia

extension CMSampleBuffer {
    public static func attachDisplayImmediatelyFlag(sampleBuffer: CMSampleBuffer) {
        guard let attachments = CMSampleBufferGetSampleAttachmentsArray(
            sampleBuffer,
            createIfNecessary: true
        ) else { return }

        let dict = unsafeBitCast(CFArrayGetValueAtIndex(attachments, 0), to: CFMutableDictionary.self)
        CFDictionarySetValue(
            dict,
            Unmanaged.passUnretained(kCMSampleAttachmentKey_DisplayImmediately).toOpaque(),
            Unmanaged.passUnretained(kCFBooleanTrue).toOpaque()
        )
    }
}
