import os
from os import path
import re
import difflib

class Comparator(object):
    def __init__(self, firstFile, secondFile):
        self.firstFile = firstFile
        self.secondFile = secondFile

        self.filesDifferent = False
        self.details = []

    def Compare(self):
        pass

class TextComparator(Comparator):

    def Compare(self):
        firstContent = open(self.firstFile, 'r', encoding='utf-8').readlines()
        secondContent = open(self.secondFile, 'r', encoding='utf-8').readlines()

        self.CompareLines(firstContent, secondContent)

    def CompareLines(self, firstContent, secondContent):
        unifiedDiff = difflib.unified_diff(firstContent, secondContent)
        diffContent = []
        for line in unifiedDiff:
            diffContent.append(line.replace('\n', ''))

        if len(diffContent) > 0:
            self.details.append('  !!! Text files are different: {}, {}'.format(self.firstFile, self.secondFile))
            self.details.extend(diffContent)
            self.filesDifferent = True

class EmlComparator(TextComparator):

    def _FilterLines(self, lines):
        filteredLines = []
        for line in lines:
            if not re.match('(Date|Message-ID):.*?', line):
                filteredLines.append(line)

        return filteredLines

    def CompareLines(self, firstContent, secondContent):
        super(EmlComparator, self).CompareLines(self._FilterLines(firstContent), self._FilterLines(secondContent))

class BinaryComparator(Comparator):

    def Compare(self):
        firstContent = open(self.firstFile, 'rb').read()
        secondContent = open(self.secondFile, 'rb').read()

        self.CompareContent(firstContent, secondContent)
        return self.filesDifferent

    def CompareContent(self, firstContent, secondContent):
        if firstContent != secondContent:
            self.filesDifferent = True
            self.details.append('  !!! Binary files are different: {}, {}'.format(self.firstFile, self.secondFile))

class PdfComparator(BinaryComparator):

    def CompareContent(self, firstContent, secondContent):

        beginToIgnore = 90
        endToIgnore = 6200

        super(PdfComparator, self).CompareContent(
            firstContent[beginToIgnore:-endToIgnore], 
            secondContent[beginToIgnore:-endToIgnore]
        )

def Get(firstFile, secondFile, extension=None):

    if extension is None:
        _, extension = os.path.splitext(firstFile)
        extension.lower()
        _, secondExtension = os.path.splitext(secondFile)
        secondFile.lower()
        assert extension == secondExtension
        extension = extension[1:]
    else:
        extension.lower()

    if extension == 'htm' or extension == 'txt' or extension == 'xml':
        comparator = TextComparator(firstFile, secondFile)

    elif extension == 'eml':
        comparator = EmlComparator(firstFile, secondFile)

    elif extension == 'pdf':
        comparator = PdfComparator(firstFile, secondFile)

    else:
        # unknown file extension
        assert False

    return comparator