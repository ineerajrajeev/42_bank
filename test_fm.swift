import FoundationModels
func test(_ r: LanguageModelSession.Response<String>) {
    print(r.result)
    print(r.content)
    print(r.text)
    print(r.value)
}
