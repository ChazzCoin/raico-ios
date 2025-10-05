//
//  PdfGenerator.swift
//  CM Transportation
//
//  Created by Michael Cather on 3/20/24.
//

import Foundation
import UIKit
import CoreGraphics
import PDFKit

class PDFGenerator {
    static func generatePagedPDF(withImage image: UIImage, overlapMargin: CGFloat = 20.0) -> Data? {
        let pdfMetaData = [
            kCGPDFContextCreator: "Vehicle Safety and Inspections",
            kCGPDFContextAuthor: "Charles Romeo"
        ]
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        let pageWidth = 8.5 * 72.0  // Width of standard US letter page, in points
        let pageHeight = 11 * 72.0  // Height of standard US letter page, in points
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        let data = renderer.pdfData { context in
            let widthScale = pageRect.width / image.size.width
            let totalHeight = image.size.height
            let scaledHeight = totalHeight * widthScale
            let effectivePageHeight = pageHeight - overlapMargin // Reduce each page's height by overlap margin
            let slices = ceil(scaledHeight / effectivePageHeight)

            for i in 0..<Int(slices) {
                context.beginPage()

                let yOffset = CGFloat(i) * effectivePageHeight / widthScale
                let sliceHeight = (i == Int(slices) - 1) ? (scaledHeight - yOffset) : (effectivePageHeight / widthScale)
                let sliceRect = CGRect(x: 0, y: yOffset, width: image.size.width, height: sliceHeight)
                let croppedCGImage = image.cgImage?.cropping(to: sliceRect)
                let croppedImage = croppedCGImage.flatMap { UIImage(cgImage: $0) }

                if let croppedImage = croppedImage {
                    let finalHeight = croppedImage.size.height * widthScale
                    let finalRect = CGRect(x: 0, y: 0, width: pageWidth, height: finalHeight)
                    croppedImage.draw(in: finalRect)
                }
            }
        }

        return data
    }
    
    static func combinePDFs(pageOne: Data?=nil, pdfDataList: [Data]) -> Data? {
        let combinedPDFDocument = PDFDocument()
        
        if let pone = pageOne {
            if let pdfDocument = PDFDocument(data: pone) {
                let pageCount = pdfDocument.pageCount
                for i in 0..<pageCount {
                    guard let page = pdfDocument.page(at: i) else { continue }
                    combinedPDFDocument.insert(page, at: combinedPDFDocument.pageCount)
                }
            }
        }
        
        for pdfData in pdfDataList {
            guard let pdfDocument = PDFDocument(data: pdfData) else { continue }
            
            let pageCount = pdfDocument.pageCount
            for i in 0..<pageCount {
                guard let page = pdfDocument.page(at: i) else { continue }
                combinedPDFDocument.insert(page, at: combinedPDFDocument.pageCount)
            }
        }
        
        return combinedPDFDocument.dataRepresentation()
    }

    static func mergePDFs(firstPdf: URL, pdfUrls: [URL], outputUrl: URL) -> Bool {
        let outputPDFDocument = PDFDocument()
        
        guard let inputPDFDocument = PDFDocument(url: firstPdf) else {
            print("Failed to load first PDF from \(firstPdf)")
            return false
        }

        let pageCount = inputPDFDocument.pageCount
        for i in 0..<pageCount {
            guard let page = inputPDFDocument.page(at: i) else { continue }
            let pageIndex = outputPDFDocument.pageCount
            outputPDFDocument.insert(page, at: pageIndex)
        }

        for pdfUrl in pdfUrls {
            guard let inputPDFDocument = PDFDocument(url: pdfUrl) else {
                print("Failed to load PDF from \(pdfUrl)")
                continue
            }

            let pageCount = inputPDFDocument.pageCount
            for i in 0..<pageCount {
                guard let page = inputPDFDocument.page(at: i) else { continue }
                let pageIndex = outputPDFDocument.pageCount
                outputPDFDocument.insert(page, at: pageIndex)
            }
        }

        // Write the combined PDF document to the output URL
        return outputPDFDocument.write(to: outputUrl)
    }
    
    //////////
    static func mergePDFs(pdfUrls: [URL], outputUrl: URL) -> Bool {
        let outputPDFDocument = PDFDocument()

        for pdfUrl in pdfUrls {
            guard let inputPDFDocument = PDFDocument(url: pdfUrl) else {
                print("Failed to load PDF from \(pdfUrl)")
                continue
            }

            let pageCount = inputPDFDocument.pageCount
            for i in 0..<pageCount {
                guard let page = inputPDFDocument.page(at: i) else { continue }
                let pageIndex = outputPDFDocument.pageCount
                outputPDFDocument.insert(page, at: pageIndex)
            }
        }

        // Write the combined PDF document to the output URL
        return outputPDFDocument.write(to: outputUrl)
    }

    
    static func generatePDF(withImage image: UIImage) -> Data? {
       let pdfMetaData = [
           kCGPDFContextCreator: "Vehicle Safety and Inspections",
           kCGPDFContextAuthor: "Charles Romeo"
       ]
       let format = UIGraphicsPDFRendererFormat()
       format.documentInfo = pdfMetaData as [String: Any]

       let pageWidth = 8.5 * 72.0  // Width of standard US letter page, in points
       let pageHeight = 15 * 72.0  // Height of standard US letter page, in points
       let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

       let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

       let data = renderer.pdfData { context in
           
           context.beginPage()
           let imageSize = image.size
           let aspectWidth = pageRect.width / imageSize.width
           let aspectHeight = pageRect.height / imageSize.height
           let aspectRatio = min(aspectWidth, aspectHeight)  // Scale the image to fit within the page

           let scaledSize = CGSize(width: imageSize.width * aspectRatio, height: imageSize.height * aspectRatio)
           let imageX = (pageRect.width - scaledSize.width) / 2
           let imageY = (pageRect.height - scaledSize.height) / 2
           let imageRect = CGRect(x: imageX, y: imageY, width: scaledSize.width, height: scaledSize.height)

           image.draw(in: imageRect)
           
       }

       return data
   }
    static func generatePagedPDFOld(withImage image: UIImage) -> Data? {
        let pdfMetaData = [
            kCGPDFContextCreator: "Vehicle Safety and Inspections",
            kCGPDFContextAuthor: "Charles Romeo"
        ]
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        let pageWidth = 8.5 * 72.0  // Width of standard US letter page, in points
        let pageHeight = 11 * 72.0  // Height of standard US letter page, in points
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        let data = renderer.pdfData { context in
            let totalHeight = image.size.height
            let widthScale = pageRect.width / image.size.width
            let scaledHeight = image.size.height * widthScale
            let slices = ceil(scaledHeight / pageHeight)

            var remainingHeight = scaledHeight

            for i in 0..<Int(slices) {
                context.beginPage()
                let yOffset = CGFloat(i) * pageHeight / widthScale
                let sliceHeight = min(pageHeight / widthScale, totalHeight - yOffset)
                let sliceRect = CGRect(x: 0, y: yOffset, width: image.size.width, height: sliceHeight)
                let croppedCGImage = image.cgImage?.cropping(to: sliceRect)
                let croppedImage = croppedCGImage.flatMap { UIImage(cgImage: $0) }
                
                if let croppedImage = croppedImage {
                    let drawHeight = min(pageHeight, remainingHeight)
                    croppedImage.draw(in: CGRect(x: 0, y: 0, width: pageWidth, height: drawHeight))
                    remainingHeight -= drawHeight
                }
            }
        }

        return data
    }
    
    static func generatePagedPDF(withImage image: UIImage) -> Data? {
            let pdfMetaData = [
                kCGPDFContextCreator: "Vehicle Safety and Inspections",
                kCGPDFContextAuthor: "Charles Romeo"
            ]
            let format = UIGraphicsPDFRendererFormat()
            format.documentInfo = pdfMetaData as [String: Any]

            let pageWidth = 8.5 * 72.0  // Width of standard US letter page, in points
            let pageHeight = 15 * 72.0  // Height of standard US letter page, in points
            let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

            let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

            let data = renderer.pdfData { context in
                let totalHeight = image.size.height
                let widthScale = pageRect.width / image.size.width
                let scaledHeight = image.size.height * widthScale
                let slices = ceil(scaledHeight / pageHeight)

                print("Image Height: \(totalHeight), Slices: \(slices)")
                var accumulatedHeight: CGFloat = 0  // Tracks the cumulative height of the rendered slices

                for i in 0..<Int(slices) {
                    context.beginPage()
                    
                    // Calculate the portion of the image to crop for this page
                    let yOffset = (accumulatedHeight / widthScale)
                    let sliceHeight = (i == Int(slices) - 1) ? (totalHeight - yOffset) : (pageHeight / widthScale)
                    let sliceRect = CGRect(x: 0, y: yOffset, width: image.size.width, height: sliceHeight)
                    let croppedCGImage = image.cgImage?.cropping(to: sliceRect)
                    let croppedImage = croppedCGImage.flatMap { UIImage(cgImage: $0) }
                    
                    if let croppedImage = croppedImage {
                        let finalHeight = (croppedImage.size.height + 100 * widthScale)
                        croppedImage.draw(in: CGRect(x: 0, y: 0, width: pageWidth, height: finalHeight))
                        accumulatedHeight += finalHeight  // Update the accumulated height based on what was actually drawn
                    }
                }
                print("Accumulated Height: \(accumulatedHeight)")
            }

            return data
        }
    
   
   // MARK: -> Works.
    static func savePDF(_ data: Data, withFileName fileName: String) -> URL? {
        // Get the document directory URL
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            print("Failed to get the documents directory")
            return nil
        }

        // Create the file URL
        let fileURL = documentsDirectory.appendingPathComponent("\(fileName).pdf")

        // Write the PDF data to the file
        do {
            try data.write(to: fileURL, options: .atomic)
            print("PDF saved: \(fileURL.path)")
            return fileURL
        } catch {
            print("Error saving PDF: \(error)")
            return nil
        }
    }
    
}
