import { tabRoute } from "@/components/TabRoute";

const route = tabRoute("taksi");
export const generateMetadata = route.generateMetadata;
export default route.Page;
