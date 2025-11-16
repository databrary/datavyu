/**
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */
package org.datavyu.views;

import org.datavyu.util.ConfigProperties;
import org.datavyu.util.FileFilters.JSONFilter;
import org.datavyu.util.FileFilters.OpfFilter;
import org.datavyu.util.FileFilters.RbFilter;

import javax.swing.*;
import javax.swing.filechooser.FileFilter;
import java.awt.*;
import java.io.File;
import java.io.FilenameFilter;


/**
 * A file chooser to use within Datavyu - overides the general JFileChooser.
 */
public final class DatavyuFileChooser {
    private JFrame frame;
    private FileDialog fileDialog;
    private File selectedFile;
    public DatavyuFileChooser() {
        frame = new JFrame();
        fileDialog = new FileDialog(frame);
    }

    /**
     * Pops up an "Open File" file chooser dialog. Note that the text that
     * appears in the approve button is determined by the L&F.
     *
     * @param parent the parent component of the dialog, can be null; see
     *               showDialog for details
     * @return The return state of the file chooser on popdown:
     * JFileChooser.CANCEL_OPTION
     * JFileChooser.APPROVE_OPTION
     * JFileCHooser.ERROR_OPTION if an error occurs or the dialog is dismissed
     */
    public int showOpenDialog(final Component parent) {
        fileDialog.setMode(FileDialog.LOAD);
        fileDialog.setTitle("Open a File");
        fileDialog.setDirectory(new File(ConfigProperties.getInstance().getLastChosenDirectory()).getAbsolutePath());
        fileDialog.setVisible(true);

        String result = fileDialog.getFile();
        String directory = fileDialog.getDirectory();
        if (result == null) {
            return JFileChooser.CANCEL_OPTION;
        }
        selectedFile = new File(directory + File.separator + result);
        ConfigProperties.getInstance().setLastChosenDirectory(directory);

        return JFileChooser.APPROVE_OPTION;
    }

    /**
     * Pops up a "Save File" file chooser dialog. Note that the text that
     * appears in the approve button is determined by the L&F.
     *
     * @param parent the parent component of the dialog, can be null; see
     *               showDialog for details
     * @return The return state of the file chooser on popdown:
     * JFileChooser.CANCEL_OPTION
     * JFileChooser.APPROVE_OPTION
     * JFileCHooser.ERROR_OPTION if an error occurs or the dialog is dismissed
     */
    public int showSaveDialog(final Component parent) {
        fileDialog.setMode(FileDialog.SAVE);
        fileDialog.setTitle("Load a File");
        fileDialog.setDirectory(new File(ConfigProperties.getInstance().getLastChosenDirectory()).getAbsolutePath());
        fileDialog.setVisible(true);

        String result = fileDialog.getFile();
        String directory = fileDialog.getDirectory();
        if (result == null) {
            return JFileChooser.CANCEL_OPTION;
        }
        selectedFile = new File(directory + File.separator + result);
        ConfigProperties.getInstance().setLastChosenDirectory(directory);

        return JFileChooser.APPROVE_OPTION;
    }

    public File getSelectedFile() {
        return selectedFile;
    }

    public void setSelectedFile(File f) {
        selectedFile = f;
    }

    public void setFileFilter(FilenameFilter ff) {
        fileDialog.setFilenameFilter(ff);
    }

    public FilenameFilter getFileFilter() {
        return fileDialog.getFilenameFilter();
    }

    public void setVisible(boolean v) {
        fileDialog.setVisible(v);
    }
}
