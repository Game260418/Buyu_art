using UnityEngine;
using System.Collections;
using System.IO;
using System;
#if UNITY_EDITOR
using UnityEditor;

[ExecuteInEditMode]
public class ExportPngFile : MonoBehaviour
{
    [MenuItem("Assets/ExportIamgeTo_exported")]//右键菜单的名称
    public static void ExportImageFile()
    {
        try
        {
            string assetpath = AssetDatabase.GetAssetPath(Selection.activeObject);
            //Debug.Log(assetpath);
            if (Path.GetExtension(assetpath) != "")
            {
                if (Path.GetExtension(assetpath) == ".asset")
                {
                    ExportPng(assetpath);
                }
            }
            else
            {
                foreach (string path in Directory.GetFiles(assetpath))
                {
                    if (Path.GetExtension(path) == ".asset")
                    {
                        ExportPng(path);
                    }
                }
            }
        }
        catch (Exception e)
        {
            Debug.LogError(e.Message + e.StackTrace);
        }

    }

    private static void ExportPng(string srcPath)
    {
        //Debug.Log(srcPath);
        Texture2D assets = AssetDatabase.LoadAssetAtPath<Texture2D>(srcPath.Substring(srcPath.IndexOf("Assets")));
        if (assets != null)
        //for (int i = 0; i < assets.Length; i++)
        {

            Texture2D texture = assets;
            string assetPath = AssetDatabase.GetAssetPath(texture);
            //Debug.Log(assetPath);
            var tImporter = AssetImporter.GetAtPath(assetPath) as TextureImporter;
            if (tImporter != null)
            {
                tImporter.textureType = TextureImporterType.Default;

                tImporter.isReadable = true;

                AssetDatabase.ImportAsset(assetPath);
                tImporter.SaveAndReimport();
                AssetDatabase.Refresh();
            }

            Texture2D outputtex = new Texture2D(texture.width, texture.height, TextureFormat.ARGB32, false);

            for (int y = 0; y < outputtex.height; ++y)
            { // each row
                for (int x = 0; x < outputtex.width; ++x)
                {
                    Color color;
                    {
                        color = texture.GetPixel(x, y);
                    }
                    //color.a = alpha;
                    outputtex.SetPixel(x, y, color);
                }
            }
            byte[] pngShot = outputtex.EncodeToPNG();
            string parentPath = Directory.GetParent(srcPath).FullName;

            string exportedPath = parentPath + "/exported/"; //生成的图片的位置
            //Debug.Log(exportedPath);
            if (!Directory.Exists(exportedPath))
            {
                Directory.CreateDirectory(exportedPath);
            }

            string fileName = exportedPath + "/" + texture.name + ".png";
            if (File.Exists(fileName))
            {
                File.Delete(fileName);
            }

            File.WriteAllBytes(fileName, pngShot);
            System.GC.Collect();
        }
    }

    private Texture2D GetTex2D()
    {
        // Create a texture the size of the screen, RGB24 format
        int width = Screen.width;
        int height = Screen.height;
        Texture2D tex = new Texture2D(width, height, TextureFormat.ARGB32, false);
        // Read screen contents into the texture
        tex.ReadPixels(new Rect(0, 0, width, height), 0, 0);
        tex.Apply();
        return tex;
    }
    void Start(){ }
}

#endif